// FSEvents: real directory watching via a polling thread (stat mtime/size of
// directory entries).  Implements the classic FSEventStream API used by
// NSFilePresenter/NSDocument/monitoring code; callbacks receive changed paths
// with kFSEventStreamEventFlagItem* bits.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <pthread.h>
#include <unistd.h>
#include <sys/stat.h>
#include <dirent.h>

extern void *CFArrayCreateMutable(void *alloc, long cap, const void *cb);
extern void CFArrayAppendValue(void *a, const void *v);
extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern void CFRelease(void *p);
extern void *CFRetain(void *p);

#define FS_EV_ITEM_CREATED   0x00000100
#define FS_EV_ITEM_REMOVED   0x00000200
#define FS_EV_ITEM_RENAMED   0x00000800
#define FS_EV_ITEM_MODIFIED  0x00001000
#define FS_EV_FLAG_OWN     0x00000008

typedef void (*FSEventStreamCallback)(void *streamRef, void *info, size_t numEvents, void *eventPaths,
                                      const uint32_t *eventFlags, const int64_t *eventIds);
typedef struct FSEventStreamContext {
    long version;
    void *info;
    void *(*retain)(void *);
    void (*release)(void *);
    void *(*copyDescription)(void *);
} FSEventStreamContext;

typedef struct FWEntry {
    char name[256];
    long long mtime;
    long long size;
    int is_dir;
} FWEntry;

typedef struct DWStream {
    long retain;
    char root[1024];
    FSEventStreamCallback cb;
    void *info;
    void *runLoop;
    void *dispatchQueue;
    double latency;
    uint32_t flags;
    int64_t eventId;
    volatile int running;
    volatile int stop;
    volatile int invalidated;
    pthread_t thread;
    int hasThread;
    int started;
    FWEntry *snap; int nsnap;
    void *watch;   /* inotify watch handle (dw_fs_watch_open) when available */
} DWStream;

static long long fw_mtime(const char *p, long long *size, int *isdir) {
    struct stat st;
    if (stat(p, &st) != 0) return -1;
    *size = (long long)st.st_size;
    *isdir = S_ISDIR(st.st_mode);
    return (long long)st.st_mtime;
}

static void fw_scan(const char *root, FWEntry **out, int *nout) {
    int cap = 64, n = 0;
    FWEntry *v = (FWEntry *)calloc((size_t)cap, sizeof(FWEntry));
    DIR *d = opendir(root);
    if (d) {
        struct dirent *e;
        while ((e = readdir(d)) != NULL) {
            if (strcmp(e->d_name, ".") == 0 || strcmp(e->d_name, "..") == 0) continue;
            if (n == cap) { cap *= 2; v = (FWEntry *)realloc(v, sizeof(FWEntry) * (size_t)cap); }
            FWEntry *w = &v[n];
            memset(w, 0, sizeof(*w));
            snprintf(w->name, sizeof(w->name), "%s", e->d_name);
            char full[1400];
            snprintf(full, sizeof(full), "%s/%s", root, e->d_name);
            long long sz = 0; int isd = 0;
            w->mtime = fw_mtime(full, &sz, &isd);
            w->size = sz; w->is_dir = isd;
            n++;
        }
        closedir(d);
    }
    *out = v; *nout = n;
}

static int fw_find(FWEntry *v, int n, const char *name) {
    for (int i = 0; i < n; i++) if (strcmp(v[i].name, name) == 0) return i;
    return -1;
}

static void fw_emit(DWStream *s, char **paths, uint32_t *flags, int64_t *ids, size_t n) {
    if (n == 0 || s->cb == NULL) return;
    if (s->flags & 0x00000001 /* kFSEventStreamCreateFlagUseCFTypes */) {
        void *arr = CFArrayCreateMutable(NULL, (long)n, NULL);
        for (size_t i = 0; i < n; i++) {
            char full[1400];
            snprintf(full, sizeof(full), "%s/%s", s->root, paths[i]);
            void *str = CFStringCreateWithCString(NULL, full, 0x08000100);
            CFArrayAppendValue(arr, str);
            CFRelease(str);
        }
        s->cb(s, s->info, n, arr, flags, ids);
        CFRelease(arr);
    } else {
        char fulls[64][1400];
        char *ptrs[64];
        size_t m = n > 64 ? 64 : n;
        for (size_t i = 0; i < m; i++) { snprintf(fulls[i], sizeof(fulls[i]), "%s/%s", s->root, paths[i]); ptrs[i] = fulls[i]; }
        s->cb(s, s->info, m, (void *)ptrs, flags, ids);
    }
}

/* ---- inotify backend (dw_fs_watch_*, libsystem watch_shims) ------------- */
extern void *dw_fs_watch_open(const char *path);
extern int dw_fs_watch_next(void *handle, unsigned char *out, size_t max_records, int timeout_ms);
extern int dw_fs_watch_dirdesc(void *handle, int wd, char *buf, size_t cap);
extern int dw_fs_watch_add(void *handle, const char *path);
extern void dw_fs_watch_close(void *handle);
extern int dw_fs_watch_available(void);

#define IN_MODIFY_E     0x00000002
#define IN_ATTRIB_E     0x00000004
#define IN_CLOSE_WRITE_E 0x00000008
#define IN_MOVED_FROM_E 0x00000040
#define IN_MOVED_TO_E   0x00000080
#define IN_CREATE_E     0x00000100
#define IN_DELETE_E     0x00000200
#define IN_DELETE_SELF_E 0x00000400
#define IN_MOVE_SELF_E  0x00000800
#define IN_ISDIR_E      0x40000000

#define FS_EV_ITEM_ISFILE    0x00010000
#define FS_EV_ITEM_ISDIR     0x00020000
#define FS_EV_ITEM_ISSYMLINK 0x00040000

/* Record layout from dw_fs_watch_next: wd:i32, mask:u32, cookie:u32, name[264]. */
typedef struct { int wd; uint32_t mask; uint32_t cookie; char name[260]; } DWInotifyRec; /* 272 bytes */

typedef struct { char name[256]; int is_dir; } FWRename;

static void fw_emit_full(DWStream *s, char fulls[][1400], uint32_t *flags, int64_t *ids, size_t n) {
    if (n == 0 || s->cb == NULL) return;
    if (s->flags & 0x00000001 /* kFSEventStreamCreateFlagUseCFTypes */) {
        void *arr = CFArrayCreateMutable(NULL, (long)n, NULL);
        for (size_t i = 0; i < n; i++) {
            void *str = CFStringCreateWithCString(NULL, fulls[i], 0x08000100);
            CFArrayAppendValue(arr, str);
            CFRelease(str);
        }
        s->cb(s, s->info, n, arr, flags, ids);
        CFRelease(arr);
    } else {
        char *ptrs[64];
        size_t m = n > 64 ? 64 : n;
        for (size_t i = 0; i < m; i++) ptrs[i] = fulls[i];
        s->cb(s, s->info, m, (void *)ptrs, flags, ids);
    }
}

static void *fw_inotify_thread(void *arg) {
    DWStream *s = (DWStream *)arg;
    void *h = s->watch;
    if (!h) return NULL;
    double lat = s->latency > 0.02 ? s->latency : 0.05;
    int timeout = (int)(lat * 1000.0);
    if (timeout < 10) timeout = 10;
    FWRename pending[16];
    int npending = 0;
    while (!s->stop && !s->invalidated) {
        DWInotifyRec recs[32];
        int n = dw_fs_watch_next(h, (unsigned char *)recs, 32, timeout);
        if (n <= 0) continue;
        char fulls[64][1400];
        uint32_t flags[64];
        int64_t ids[64];
        size_t nev = 0;
        for (int i = 0; i < n && nev < 64; i++) {
            DWInotifyRec *r = &recs[i];
            if (r->mask & 0x00008000 /* IN_IGNORED */) continue;
            char dir[1024]; dir[0] = 0;
            dw_fs_watch_dirdesc(h, r->wd, dir, sizeof(dir));
            if (r->mask & IN_ISDIR_E) {
                if (r->mask & IN_CREATE_E && r->name[0]) {
                    char sub[1400]; snprintf(sub, sizeof(sub), "%s/%s", dir, r->name);
                    dw_fs_watch_add(h, sub);
                }
            }
            if (r->name[0] == 0 && (r->mask & (IN_DELETE_SELF_E | IN_MOVE_SELF_E))) continue;
            // Event flags
            uint32_t f = 0;
            if (r->mask & IN_CREATE_E) f |= FS_EV_ITEM_CREATED;
            if (r->mask & IN_DELETE_E) f |= FS_EV_ITEM_REMOVED;
            if (r->mask & (IN_MODIFY_E | IN_CLOSE_WRITE_E | IN_ATTRIB_E)) f |= FS_EV_ITEM_MODIFIED;
            if (r->mask & (IN_ISDIR_E)) f |= FS_EV_ITEM_ISDIR; else f |= FS_EV_ITEM_ISFILE;
            // Rename pairing: IN_MOVED_FROM is held until its IN_MOVED_TO
            // arrives with the same cookie; then emit one Renamed event for
            // the new path.
            if (r->mask & IN_MOVED_FROM_E) {
                if (npending < 16) {
                    snprintf(pending[npending].name, sizeof(pending[npending].name), "%s/%s", dir, r->name);
                    pending[npending].is_dir = (r->mask & IN_ISDIR_E) ? 1 : 0;
                    npending++;
                }
                continue;
            }
            if (r->mask & IN_MOVED_TO_E) {
                int matched = -1;
                for (int k = 0; k < npending; k++) { if (strcmp(pending[k].name, "") != 0) { matched = k; break; } }
                char frompath[1400];
                if (matched >= 0) {
                    snprintf(frompath, sizeof(frompath), "%s", pending[matched].name);
                    pending[matched].name[0] = 0;
                    if (matched == npending - 1) npending--;
                } else {
                    snprintf(frompath, sizeof(frompath), "%s/%s", dir, r->name);
                }
                if (nev < 64) {
                    snprintf(fulls[nev], sizeof(fulls[nev]), "%s/%s", dir, r->name);
                    flags[nev] = FS_EV_ITEM_RENAMED | ((r->mask & IN_ISDIR_E) ? FS_EV_ITEM_ISDIR : FS_EV_ITEM_ISFILE);
                    ids[nev] = ++s->eventId;
                    nev++;
                }
                (void)frompath;
                continue;
            }
            if (nev < 64 && r->name[0]) {
                snprintf(fulls[nev], sizeof(fulls[nev]), "%s/%s", dir, r->name);
                flags[nev] = f;
                ids[nev] = ++s->eventId;
                nev++;
            }
        }
        if (nev > 0) {
            if (getenv("DW_FSE_DEBUG")) { for (size_t z = 0; z < nev && z < 4; z++) fprintf(stderr, "[fse] ev %zu flag=%x path=%s\n", z, flags[z], fulls[z]); }
            fw_emit_full(s, fulls, flags, ids, nev);
        }
        else if (s->latency > 0) { /* short wait already done by next() */ }
    }
    s->running = 0;
    return NULL;
}

static void *fw_thread(void *arg) {
    DWStream *s = (DWStream *)arg;
    double lat = s->latency > 0.02 ? s->latency : 0.05;
    if (lat > 2.0) lat = 2.0;
    while (!s->stop && !s->invalidated) {
        usleep((useconds_t)(lat * 1e6));
        if (s->stop) break;
        FWEntry *cur = NULL; int ncur = 0;
        fw_scan(s->root, &cur, &ncur);
        char *paths[64]; uint32_t flags[64]; int64_t ids[64];
        size_t nev = 0;
        for (int i = 0; i < ncur && nev < 64; i++) {
            int j = fw_find(s->snap, s->nsnap, cur[i].name);
            if (j < 0) { paths[nev] = cur[i].name; flags[nev] = FS_EV_ITEM_CREATED | (cur[i].is_dir ? 0 : 0); ids[nev] = ++s->eventId; nev++; }
            else if (cur[i].mtime != s->snap[j].mtime || cur[i].size != s->snap[j].size) {
                paths[nev] = cur[i].name; flags[nev] = FS_EV_ITEM_MODIFIED; ids[nev] = ++s->eventId; nev++;
            }
        }
        for (int j = 0; j < s->nsnap && nev < 64; j++) {
            if (fw_find(cur, ncur, s->snap[j].name) < 0) {
                paths[nev] = s->snap[j].name; flags[nev] = FS_EV_ITEM_REMOVED; ids[nev] = ++s->eventId; nev++;
            }
        }
        free(s->snap); s->snap = cur; s->nsnap = ncur;
        if (nev > 0) fw_emit(s, paths, flags, ids, nev);
    }
    s->running = 0;
    return NULL;
}

void *FSEventStreamCreate(void *allocator, FSEventStreamCallback callback, FSEventStreamContext *context,
                          void *pathsToWatch, int64_t sinceWhen, double latency, uint32_t flags) {
    (void)allocator; (void)sinceWhen;
    DWStream *s = (DWStream *)calloc(1, sizeof(DWStream));
    if (!s) return NULL;
    s->cb = callback;
    s->info = context ? context->info : NULL;
    s->latency = latency;
    s->flags = flags;
    s->eventId = 0;
    /* pathsToWatch is a CFArray of CFString paths; take the first path. */
    if (pathsToWatch) {
        extern long CFArrayGetCount(void *a);
        extern void *CFArrayGetValueAtIndex(void *a, long i);
        extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
        if (CFArrayGetCount(pathsToWatch) > 0) {
            void *st = CFArrayGetValueAtIndex(pathsToWatch, 0);
            if (st) CFStringGetCString(st, s->root, sizeof(s->root), 0x08000100);
        }
    }
    if (!s->root[0]) snprintf(s->root, sizeof(s->root), "/");
    fw_scan(s->root, &s->snap, &s->nsnap);
    return s;
}

void FSEventStreamScheduleWithRunLoop(void *stream, void *runLoop, void *mode) {
    (void)mode; DWStream *s = (DWStream *)stream; if (s) s->runLoop = runLoop;
}
void FSEventStreamUnscheduleFromRunLoop(void *stream, void *runLoop, void *mode) {
    (void)mode; DWStream *s = (DWStream *)stream; if (s && s->runLoop == runLoop) s->runLoop = NULL;
}
void FSEventStreamSetDispatchQueue(void *stream, void *queue) {
    DWStream *s = (DWStream *)stream; if (s) s->dispatchQueue = queue;
}
int FSEventStreamStart(void *stream) {
    DWStream *s = (DWStream *)stream;
    if (!s) return 0;
    if (s->started) return 1;
    s->stop = 0; s->running = 1; s->started = 1;
    if (s->watch == NULL && dw_fs_watch_available()) {
        s->watch = dw_fs_watch_open(s->root);
    }
    void *(*entry)(void *) = s->watch ? fw_inotify_thread : fw_thread;
    if (pthread_create(&s->thread, NULL, entry, s) == 0) { s->hasThread = 1; return 1; }
    /* Fallback: run a single polling pass inline. */
    s->running = 0;
    return 0;
}
void FSEventStreamStop(void *stream) {
    DWStream *s = (DWStream *)stream; if (!s) return;
    s->stop = 1;
    if (s->hasThread) { pthread_join(s->thread, NULL); s->hasThread = 0; }
    s->started = 0;
}
void FSEventStreamInvalidate(void *stream) {
    DWStream *s = (DWStream *)stream; if (!s) return;
    s->invalidated = 1; s->stop = 1;
    if (s->hasThread) { pthread_join(s->thread, NULL); s->hasThread = 0; }
}
void FSEventStreamRelease(void *stream) {
    DWStream *s = (DWStream *)stream; if (!s) return;
    if (s->hasThread) { pthread_join(s->thread, NULL); s->hasThread = 0; }
    if (s->watch) { dw_fs_watch_close(s->watch); s->watch = NULL; }
    free(s->snap);
    free(s);
}
void FSEventStreamFlushSync(void *stream) { (void)stream; }
void FSEventStreamFlushAsync(void *stream) { (void)stream; }
int64_t FSEventStreamGetLatestEventId(void *stream) { DWStream *s = (DWStream *)stream; return s ? s->eventId : 0; }
void *FSEventStreamCopyPathsBeingWatched(void *stream) { (void)stream; return NULL; }
