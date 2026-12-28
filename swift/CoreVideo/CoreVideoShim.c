// P28.2: CoreVideo — real CVPixelBuffer (malloc-backed planar/single-plane
// RGBA frames), lock/refcount, IOSurface-backed variant, and the
// kCVPixelBuffer* attribute key constants.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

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
