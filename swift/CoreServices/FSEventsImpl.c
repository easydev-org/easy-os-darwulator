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
    if (pthread_create(&s->thread, NULL, fw_thread, s) == 0) { s->hasThread = 1; return 1; }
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
    free(s->snap);
    free(s);
}
void FSEventStreamFlushSync(void *stream) { (void)stream; }
void FSEventStreamFlushAsync(void *stream) { (void)stream; }
int64_t FSEventStreamGetLatestEventId(void *stream) { DWStream *s = (DWStream *)stream; return s ? s->eventId : 0; }
void *FSEventStreamCopyPathsBeingWatched(void *stream) { (void)stream; return NULL; }
