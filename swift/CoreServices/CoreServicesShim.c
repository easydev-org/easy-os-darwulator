#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <sys/stat.h>
#include <unistd.h>

// ---- CoreFoundation helpers (Rust CoreFoundation ABI) ----
extern void *CFURLCopyFileSystemPath(void *url, int style);
extern void *CFURLGetString(void *url);
extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
extern void CFRelease(void *p);
extern long CFArrayGetCount(void *a);
extern void *CFArrayGetValueAtIndex(void *a, long i);

// Host-side detached process spawn (libsystem): runs argv[0] with args, no wait.
extern int dw_proc_spawn(const char *path, const char *argv, unsigned long argv_len);
// Host-side `wine`-style launcher: runs a guest Mach-O under darwulator-rt.
extern const char *dw_self_rt_path(void);

static int url_to_path(void *url, char *out, size_t cap) {
    if (!url) return 0;
    void *s = CFURLCopyFileSystemPath(url, 0);
    if (!s) s = CFURLGetString(url);
    if (!s) return 0;
    int ok = CFStringGetCString(s, out, (long)cap, 0x08000100);
    CFRelease(s);
    return ok;
}

static int file_exists(const char *p) { struct stat st; return stat(p, &st) == 0; }
static int is_dir(const char *p) { struct stat st; return stat(p, &st) == 0 && S_ISDIR(st.st_mode); }

/* Parse Contents/Info.plist for CFBundleExecutable (simple text scan; the
   plist is XML written by the app). */
static int plist_executable(const char *plist, char *out, size_t cap) {
    FILE *f = fopen(plist, "rb");
    if (!f) return 0;
    fseek(f, 0, SEEK_END); long n = ftell(f); fseek(f, 0, SEEK_SET);
    if (n <= 0 || n > 1 << 20) { fclose(f); return 0; }
    char *buf = (char *)malloc((size_t)n + 1);
    if (!buf) { fclose(f); return 0; }
    if (fread(buf, 1, (size_t)n, f) != (size_t)n) { free(buf); fclose(f); return 0; }
    buf[n] = 0; fclose(f);
    int ok = 0;
    const char *k = strstr(buf, "<key>CFBundleExecutable</key>");
    if (k) {
        const char *s = strstr(k, "<string>");
        if (s) {
            s += 8;
            const char *e = strstr(s, "</string>");
            if (e) {
                size_t l = (size_t)(e - s);
                if (l >= cap) l = cap - 1;
                memcpy(out, s, l); out[l] = 0; ok = 1;
            }
        }
    }
    free(buf);
    return ok;
}

static int spawn_guest(const char *exe) {
    const char *rt = dw_self_rt_path();
    if (!rt || !rt[0]) rt = "darwulator-rt";
    /* argv: <rt>\0<exe>\0 ; dw_proc_spawn takes NUL-separated argv where
       argv[0] is the program name. */
    size_t l1 = strlen(rt), l2 = strlen(exe);
    char *argv = (char *)malloc(l1 + l2 + 4);
    if (!argv) return -1;
    memcpy(argv, rt, l1 + 1);
    memcpy(argv + l1 + 1, exe, l2 + 1);
    int rc = dw_proc_spawn(rt, argv, l1 + l2 + 2);
    free(argv);
    return rc;
}

/* Launch an app bundle (.app directory) by resolving Contents/Info.plist's
   CFBundleExecutable, or run a plain executable file directly. */
static int open_path(const char *path) {
    if (!path || !path[0]) return -10811;
    char exe[1024];
    if (is_dir(path)) {
        char plist[1200];
        snprintf(plist, sizeof(plist), "%s/Contents/Info.plist", path);
        char name[256] = {0};
        if (!plist_executable(plist, name, sizeof(name))) snprintf(name, sizeof(name), "%s", "App");
        snprintf(exe, sizeof(exe), "%s/Contents/MacOS/%s", path, name);
        if (!file_exists(exe)) return -10814;
        return spawn_guest(exe) == 0 ? 0 : -10810;
    }
    if (file_exists(path)) {
        /* plain file: if executable, run it; otherwise treat as "opened" */
        if (access(path, 1) == 0) return spawn_guest(path) == 0 ? 0 : -10810;
        return 0;
    }
    return -43; /* fnfErr */
}

int LSOpenCFURLRef(void *url, void **out) {
    if (out) *out = NULL;
    char path[1024];
    if (!url_to_path(url, path, sizeof(path))) return -10811;
    return open_path(path);
}

int LSOpenURLsWithRole(void *urls, uint32_t role, void *asn, void *appUrls, void **psn, long *err) {
    (void)role; (void)asn; (void)appUrls; (void)psn;
    if (!urls) return -10811;
    long n = CFArrayGetCount(urls);
    int last = -10811;
    for (long i = 0; i < n; i++) {
        void *u = CFArrayGetValueAtIndex(urls, i);
        char path[1024];
        if (u && url_to_path(u, path, sizeof(path))) last = open_path(path);
    }
    if (err) *err = last;
    return last;
}

void *LSCopyDefaultApplicationURLForURL(void *url, uint32_t role, void **err) { (void)url; (void)role; if (err) *err = NULL; return NULL; }
void *LSCopyDefaultApplicationURLForContentType(void *type, uint32_t role, void **err) { (void)type; (void)role; if (err) *err = NULL; return NULL; }
int LSRegisterURL(void *url, int update) { (void)url; (void)update; return 0; }
int LSGetApplicationForURL(void *url, uint32_t role, void **appUrl, void **appRef) { (void)url; (void)role; if (appUrl) *appUrl = NULL; if (appRef) *appRef = NULL; return -10811; }
void *UTTypeCreatePreferredIdentifierForTag(void *tagClass, void *tag, void *conformingTo) { return NULL; }
void *UTTypeCopyPreferredTagWithClass(void *uttype, void *tagClass) { return NULL; }
void *UTTypeCopyAllTagsWithClass(void *uttype, void *tagClass, uint32_t opts) { return NULL; }
void *UTTypeCreateAllIdentifiersForTag(void *tagClass, void *tag, void *conformingTo) { return NULL; }
int UTTypeConformsTo(void *t, void *c) { return 0; }
