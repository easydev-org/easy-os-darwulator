// P28.2: CoreVideo — real CVPixelBuffer (malloc-backed planar/single-plane
// RGBA frames), lock/refcount, IOSurface-backed variant, and the
// kCVPixelBuffer* attribute key constants.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);

typedef struct CVPixBuf {
    int w, h, bpr, fmt;
    void *data;
    int locked;
    int rc;
    int owns;
    void *iosurface;
} CVPixBuf;

static const void *cvkey(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }
const void *kCVPixelBufferPixelFormatTypeKey = 0;
const void *kCVPixelBufferWidthKey = 0;
const void *kCVPixelBufferHeightKey = 0;
const void *kCVPixelBufferBytesPerRowAlignmentKey = 0;
const void *kCVPixelBufferIOSurfacePropertiesKey = 0;
const void *kCVPixelBufferCGImageCompatibilityKey = 0;
const void *kCVPixelBufferCGBitmapContextCompatibilityKey = 0;
const void *kCVPixelBufferOpenGLCompatibilityKey = 0;
const void *kCVPixelBufferMetalCompatibilityKey = 0;
__attribute__((constructor)) static void cv_init_keys(void) {
    kCVPixelBufferPixelFormatTypeKey = cvkey("PixelFormatType");
    kCVPixelBufferWidthKey = cvkey("Width");
    kCVPixelBufferHeightKey = cvkey("Height");
    kCVPixelBufferBytesPerRowAlignmentKey = cvkey("BytesPerRowAlignment");
    kCVPixelBufferIOSurfacePropertiesKey = cvkey("IOSurfaceProperties");
    kCVPixelBufferCGImageCompatibilityKey = cvkey("CGImageCompatibility");
    kCVPixelBufferCGBitmapContextCompatibilityKey = cvkey("CGBitmapContextCompatibility");
    kCVPixelBufferOpenGLCompatibilityKey = cvkey("OpenGLCompatibility");
    kCVPixelBufferMetalCompatibilityKey = cvkey("MetalCompatibility");
}

static int bpp_for_fmt(uint32_t fmt) {
    // 'RGBA'/'BGRA'/'ARGB'/'422Y' etc: default 4 bytes per pixel
    if (fmt == 0x20) return 1; // '32' = 32ARGB
    return 4;
}

int CVPixelBufferCreate(void *alloc, size_t w, size_t h, uint32_t fmt, void *attrs, void **out) {
    (void)alloc; (void)attrs;
    if (!out) return -6661;
    if (w == 0 || h == 0 || w > 16384 || h > 16384) return -6661;
    CVPixBuf *b = (CVPixBuf*)calloc(1, sizeof(CVPixBuf));
    b->w = (int)w; b->h = (int)h; b->fmt = (int)fmt;
    b->bpr = (int)w * bpp_for_fmt(fmt);
    b->data = calloc(1, (size_t)b->bpr * h);
    if (!b->data) { free(b); return -6661; }
    b->rc = 1; b->owns = 1;
    *out = b;
    return 0;
}
int CVPixelBufferCreateWithBytes(void *alloc, size_t w, size_t h, uint32_t fmt, void *base, size_t bpr, void *rel, void *ctx, void *attrs, void **out) {
    (void)alloc; (void)rel; (void)ctx; (void)attrs;
    if (!out) return -6661;
    CVPixBuf *b = (CVPixBuf*)calloc(1, sizeof(CVPixBuf));
    b->w = (int)w; b->h = (int)h; b->bpr = (int)bpr; b->fmt = (int)fmt;
    b->data = base; b->rc = 1; b->owns = 0;
    *out = b;
    return 0;
}
void *CVPixelBufferRetain(void *b) { if (b) ((CVPixBuf*)b)->rc++; return b; }
void CVPixelBufferRelease(void *b) {
    if (!b) return;
    CVPixBuf *p = (CVPixBuf*)b;
    if (--p->rc > 0) return;
    if (p->owns) free(p->data);
    free(p);
}
size_t CVPixelBufferGetWidth(void *b) { return b ? (size_t)((CVPixBuf*)b)->w : 0; }
size_t CVPixelBufferGetHeight(void *b) { return b ? (size_t)((CVPixBuf*)b)->h : 0; }
size_t CVPixelBufferGetBytesPerRow(void *b) { return b ? (size_t)((CVPixBuf*)b)->bpr : 0; }
size_t CVPixelBufferGetDataSize(void *b) { return b ? (size_t)((CVPixBuf*)b)->bpr * (size_t)((CVPixBuf*)b)->h : 0; }
void *CVPixelBufferGetBaseAddress(void *b) { return b ? ((CVPixBuf*)b)->data : NULL; }
void *CVPixelBufferGetBaseAddressOfPlane(void *b, size_t plane) { (void)plane; return CVPixelBufferGetBaseAddress(b); }
uint32_t CVPixelBufferGetPixelFormatType(void *b) { return b ? (uint32_t)((CVPixBuf*)b)->fmt : 0; }
size_t CVPixelBufferGetPlaneCount(void *b) { (void)b; return 1; }
int CVPixelBufferIsPlanar(void *b) { (void)b; return 0; }
int CVPixelBufferLockBaseAddress(void *b, uint64_t f) { (void)f; if (b) ((CVPixBuf*)b)->locked = 1; return 0; }
int CVPixelBufferUnlockBaseAddress(void *b, uint64_t f) { (void)f; if (b) ((CVPixBuf*)b)->locked = 0; return 0; }
int CVPixelBufferGetLockCount(void *b) { return b ? ((CVPixBuf*)b)->locked : 0; }
void *CVPixelBufferGetIOSurface(void *b) { return b ? ((CVPixBuf*)b)->iosurface : NULL; }
void CVPixelBufferSetIOSurface(void *b, void *s) { if (b) ((CVPixBuf*)b)->iosurface = s; }
void *CVPixelBufferCreateResolvedAttributesDictionary(void *alloc, void *attrs, void **out) { (void)alloc; (void)attrs; if (out) *out = NULL; return NULL; }

// ---- CVDisplayLink (P2.3): real display-link timer -------------------------
// A CVDisplayLink fires its output callback on a worker thread at the display
// refresh interval (default 60 Hz).  The callback receives CVTimeStamps with
// videoTime/hostTime/videoRefreshPeriod/rateScalar set, matching the
// CoreVideo contract closely enough for render loops (e.g. Metal/CAMetalLayer
// frame pacing, NSView display links).  A null callback + start returns
// kCVReturnDisplayLinkCallbacksNotSet (-6673).

#include <pthread.h>
#include <unistd.h>

#define DW_DL_TIMEBASE 1000000000LL /* videoTimeScale = 1e9 (nanoseconds) */
#define DW_DL_FPS 60
#define DW_DL_PERIOD_NS (DW_DL_TIMEBASE / DW_DL_FPS)

typedef struct DWCVTimeStamp {
    uint32_t version;
    int32_t videoTimeScale;
    int64_t videoTime;
    uint64_t hostTime;
    double rateScalar;
    int64_t videoRefreshPeriod;
    uint8_t smpte[24];   /* CVSMPTETime */
    uint64_t flags;      /* offset 64 */
    uint64_t reserved;   /* offset 72, sizeof 80 */
} DWCVTimeStamp;

typedef int (*CVDisplayLinkOutputCallback)(void *displayLink, const DWCVTimeStamp *inNow,
                                           const DWCVTimeStamp *inOutputTime, void *flagsIn,
                                           void *flagsOut, void *userInfo);
typedef int (^DWCVDisplayLinkOutputHandler)(void *displayLink, const DWCVTimeStamp *inNow,
                                            const DWCVTimeStamp *inOutputTime, void *flagsIn,
                                            void *flagsOut);

struct DWDisplayLink {
    long rc;
    unsigned int displayID;
    CVDisplayLinkOutputCallback cb;
    void *info;
    DWCVDisplayLinkOutputHandler handler;
    volatile int running;
    volatile int stop;
    volatile int started;
    pthread_t thread;
    int hasThread;
    uint64_t frame;
    pthread_mutex_t mu;
    pthread_cond_t cv;
};

static const long DL_TYPE_ID = 0x44535644; /* 'DSVD' */

static uint64_t dl_mono_ns(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ULL + (uint64_t)ts.tv_nsec;
}

static void *dl_thread(void *arg) {
    struct DWDisplayLink *dl = (struct DWDisplayLink *)arg;
    while (1) {
        pthread_mutex_lock(&dl->mu);
        if (dl->stop) { pthread_mutex_unlock(&dl->mu); break; }
        struct timespec ts;
        clock_gettime(CLOCK_REALTIME, &ts);
        ts.tv_nsec += 16 * 1000000L;
        if (ts.tv_nsec >= 1000000000L) { ts.tv_sec++; ts.tv_nsec -= 1000000000L; }
        (void)pthread_cond_timedwait(&dl->cv, &dl->mu, &ts);
        int stop = dl->stop;
        pthread_mutex_unlock(&dl->mu);
        if (stop) break;
        DWCVTimeStamp now, out;
        memset(&now, 0, sizeof(now));
        memset(&out, 0, sizeof(out));
        uint64_t t = dl_mono_ns();
        now.version = 0; now.videoTimeScale = DW_DL_TIMEBASE; now.videoTime = (int64_t)t;
        now.hostTime = t; now.rateScalar = 1.0; now.videoRefreshPeriod = DW_DL_PERIOD_NS;
        now.flags = (1u << 0) | (1u << 1) | (1u << 3) | (1u << 4);
        out = now;
        out.videoTime = (int64_t)(t + DW_DL_PERIOD_NS);
        out.hostTime = t + DW_DL_PERIOD_NS;
        uint64_t flagsIn = 0, flagsOut = 0;
        if (dl->cb) (void)dl->cb(dl, &now, &out, (void *)(uintptr_t)flagsIn, &flagsOut, dl->info);
        else if (dl->handler) (void)dl->handler(dl, &now, &out, (void *)(uintptr_t)flagsIn, &flagsOut);
        dl->frame++;
    }
    dl->running = 0;
    return NULL;
}

int CVDisplayLinkCreateWithActiveCGDisplays(void **out) {
    if (!out) return -6661;
    struct DWDisplayLink *dl = (struct DWDisplayLink *)calloc(1, sizeof(struct DWDisplayLink));
    if (!dl) return -6661;
    dl->rc = 1; dl->displayID = 1;
    pthread_mutex_init(&dl->mu, NULL);
    pthread_cond_init(&dl->cv, NULL);
    *out = dl;
    return 0;
}

int CVDisplayLinkCreateWithCGDisplays(unsigned int *displayArray, long count, void **out) {
    int rc = CVDisplayLinkCreateWithActiveCGDisplays(out);
    if (rc == 0 && displayArray && count > 0) ((struct DWDisplayLink *)*out)->displayID = displayArray[0];
    return rc;
}

int CVDisplayLinkCreateWithCGDisplay(unsigned int displayID, void **out) {
    int rc = CVDisplayLinkCreateWithActiveCGDisplays(out);
    if (rc == 0) ((struct DWDisplayLink *)*out)->displayID = displayID;
    return rc;
}

int CVDisplayLinkSetCurrentCGDisplay(void *link, unsigned int displayID) {
    if (!link) return -6661;
    ((struct DWDisplayLink *)link)->displayID = displayID;
    return 0;
}
unsigned int CVDisplayLinkGetCurrentCGDisplay(void *link) { return link ? ((struct DWDisplayLink *)link)->displayID : 1; }

int CVDisplayLinkSetOutputCallback(void *link, void *cb, void *userInfo) {
    if (!link) return -6661;
    struct DWDisplayLink *dl = (struct DWDisplayLink *)link;
    dl->cb = (CVDisplayLinkOutputCallback)cb;
    dl->info = userInfo;
    return 0;
}

int CVDisplayLinkSetOutputHandler(void *link, void *handler) {
    if (!link) return -6661;
    ((struct DWDisplayLink *)link)->handler = (DWCVDisplayLinkOutputHandler)handler;
    return 0;
}

int CVDisplayLinkStart(void *link) {
    if (!link) return -6661;
    struct DWDisplayLink *dl = (struct DWDisplayLink *)link;
    if (dl->started && dl->running) return -6671; /* already running */
    if (!dl->cb && !dl->handler) return -6673;    /* callbacks not set */
    dl->stop = 0;
    dl->running = 1;
    dl->started = 1;
    if (pthread_create(&dl->thread, NULL, dl_thread, dl) == 0) { dl->hasThread = 1; return 0; }
    dl->running = 0;
    return -6661;
}

int CVDisplayLinkStop(void *link) {
    if (!link) return -6661;
    struct DWDisplayLink *dl = (struct DWDisplayLink *)link;
    if (!dl->started) return -6672; /* not running */
    pthread_mutex_lock(&dl->mu);
    dl->stop = 1;
    pthread_cond_signal(&dl->cv);
    pthread_mutex_unlock(&dl->mu);
    if (dl->hasThread) { pthread_join(dl->thread, NULL); dl->hasThread = 0; }
    dl->started = 0;
    return 0;
}

int CVDisplayLinkIsRunning(void *link) {
    return (link && ((struct DWDisplayLink *)link)->running) ? 1 : 0;
}

void CVDisplayLinkRetain(void *link) { if (link) ((struct DWDisplayLink *)link)->rc++; }
void CVDisplayLinkRelease(void *link) {
    if (!link) return;
    struct DWDisplayLink *dl = (struct DWDisplayLink *)link;
    if (--dl->rc > 0) return;
    CVDisplayLinkStop(link);
    free(dl);
}
unsigned long CVDisplayLinkGetTypeID(void) { return (unsigned long)DL_TYPE_ID; }

typedef struct { int64_t timeValue; int32_t timeScale; int32_t flags; } DWCVTime;

DWCVTime CVDisplayLinkGetNominalOutputVideoRefreshPeriod(void *link) {
    DWCVTime t = { 1, DW_DL_FPS, 0 }; /* 1/60 s = 16.67 ms */
    (void)link;
    return t;
}
DWCVTime CVDisplayLinkGetOutputVideoLatency(void *link) {
    DWCVTime t = { 0, DW_DL_FPS, 0 };
    (void)link;
    return t;
}
double CVDisplayLinkGetActualOutputVideoRefreshPeriod(void *link) {
    return (link && ((struct DWDisplayLink *)link)->running) ? (1.0 / (double)DW_DL_FPS) : 0.0;
}
int CVDisplayLinkGetCurrentTime(void *link, void *outTime) {
    if (!link || !outTime) return -6661;
    DWCVTimeStamp *ts = (DWCVTimeStamp *)outTime;
    memset(ts, 0, sizeof(*ts));
    uint64_t t = dl_mono_ns();
    ts->videoTimeScale = DW_DL_TIMEBASE;
    ts->videoTime = (int64_t)t;
    ts->hostTime = t;
    ts->rateScalar = 1.0;
    ts->videoRefreshPeriod = DW_DL_PERIOD_NS;
    ts->flags = (1u << 0) | (1u << 1) | (1u << 3) | (1u << 4);
    return 0;
}
int CVDisplayLinkSetCurrentCGDisplayFromOpenGLContext(void *link, void *cgl, void *pf) { (void)link; (void)cgl; (void)pf; return 0; }
void CVDisplayLinkSetDisplayCallback(void *link, void *cb) { (void)link; (void)cb; }
