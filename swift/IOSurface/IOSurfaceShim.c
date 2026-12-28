// P28.2: IOSurface — real CPU-backed surface with CFDictionary properties
// (kIOSurfaceWidth/Height/BytesPerRow/BytesPerElement/AllocSize), lock/
// unlock with seed, retain/release, and a stable unique ID.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern void *CFDictionaryGetValue(void *d, const void *k);
extern long CFNumberGetValue(void *n, int type, void *out);

typedef struct IOSurf {
    int w, h, bpr, bpe;
    void *data;
    int locked;
    int rc;
    uint32_t id;
    uint32_t seed;
} IOSurf;

static uint32_t g_next_id = 0x1000;
static const void *kWidth, *kHeight, *kBpr, *kAlloc, *kBpe, *kElemW, *kElemH, *kPlane;
__attribute__((constructor)) static void io_init_keys(void) {
    kWidth = CFStringCreateWithCString(NULL, "IOSurfaceWidth", 0x08000100);
    kHeight = CFStringCreateWithCString(NULL, "IOSurfaceHeight", 0x08000100);
    kBpr = CFStringCreateWithCString(NULL, "IOSurfaceBytesPerRow", 0x08000100);
    kAlloc = CFStringCreateWithCString(NULL, "IOSurfaceAllocSize", 0x08000100);
    kBpe = CFStringCreateWithCString(NULL, "IOSurfaceBytesPerElement", 0x08000100);
    kElemW = CFStringCreateWithCString(NULL, "IOSurfaceElementWidth", 0x08000100);
    kElemH = CFStringCreateWithCString(NULL, "IOSurfaceElementHeight", 0x08000100);
    kPlane = CFStringCreateWithCString(NULL, "IOSurfacePlaneInfo", 0x08000100);
}
const void *kIOSurfaceWidth = 0, *kIOSurfaceHeight = 0, *kIOSurfaceBytesPerRow = 0,
    *kIOSurfaceAllocSize = 0, *kIOSurfaceBytesPerElement = 0, *kIOSurfaceElementWidth = 0,
    *kIOSurfaceElementHeight = 0, *kIOSurfaceOffset = 0, *kIOSurfacePlaneInfo = 0,
    *kIOSurfacePlaneWidth = 0, *kIOSurfacePlaneHeight = 0, *kIOSurfacePlaneBytesPerRow = 0,
    *kIOSurfacePlaneOffset = 0, *kIOSurfacePlaneSize = 0, *kIOSurfacePlaneBytesPerElement = 0,
    *kIOSurfacePlaneElementWidth = 0, *kIOSurfacePlaneElementHeight = 0,
    *kIOSurfacePixelFormat = 0, *kIOSurfaceIsGlobal = 0, *kIOSurfaceCacheMode = 0;
__attribute__((constructor)) static void io_init_public_keys(void) {
    kIOSurfaceWidth = kWidth; kIOSurfaceHeight = kHeight; kIOSurfaceBytesPerRow = kBpr;
    kIOSurfaceAllocSize = kAlloc; kIOSurfaceBytesPerElement = kBpe;
    kIOSurfaceElementWidth = kElemW; kIOSurfaceElementHeight = kElemH;
    kIOSurfaceOffset = CFStringCreateWithCString(NULL, "IOSurfaceOffset", 0x08000100);
    kIOSurfacePlaneInfo = kPlane;
    kIOSurfacePlaneWidth = CFStringCreateWithCString(NULL, "IOSurfacePlaneWidth", 0x08000100);
    kIOSurfacePlaneHeight = CFStringCreateWithCString(NULL, "IOSurfacePlaneHeight", 0x08000100);
    kIOSurfacePlaneBytesPerRow = CFStringCreateWithCString(NULL, "IOSurfacePlaneBytesPerRow", 0x08000100);
    kIOSurfacePlaneOffset = CFStringCreateWithCString(NULL, "IOSurfacePlaneOffset", 0x08000100);
    kIOSurfacePlaneSize = CFStringCreateWithCString(NULL, "IOSurfacePlaneSize", 0x08000100);
    kIOSurfacePlaneBytesPerElement = CFStringCreateWithCString(NULL, "IOSurfacePlaneBytesPerElement", 0x08000100);
    kIOSurfacePlaneElementWidth = CFStringCreateWithCString(NULL, "IOSurfacePlaneElementWidth", 0x08000100);
    kIOSurfacePlaneElementHeight = CFStringCreateWithCString(NULL, "IOSurfacePlaneElementHeight", 0x08000100);
    kIOSurfacePixelFormat = CFStringCreateWithCString(NULL, "IOSurfacePixelFormat", 0x08000100);
    kIOSurfaceIsGlobal = CFStringCreateWithCString(NULL, "IOSurfaceIsGlobal", 0x08000100);
    kIOSurfaceCacheMode = CFStringCreateWithCString(NULL, "IOSurfaceCacheMode", 0x08000100);
}

static long dict_num(void *props, const void *key, long def) {
    if (!props || !key) return def;
    void *v = CFDictionaryGetValue(props, key);
    if (!v) return def;
    int64_t out = def;
    if (CFNumberGetValue(v, 4, &out)) return (long)out;
    return def;
}

void *IOSurfaceCreate(void *props) {
    long w = dict_num(props, kWidth, 64), h = dict_num(props, kHeight, 64);
    long bpe = dict_num(props, kBpe, 4);
    long bpr = dict_num(props, kBpr, w * bpe);
    if (w <= 0 || h <= 0 || w > 16384 || h > 16384) return NULL;
    IOSurf *s = (IOSurf*)calloc(1, sizeof(IOSurf));
    s->w = (int)w; s->h = (int)h; s->bpr = (int)bpr; s->bpe = (int)bpe;
    s->data = calloc(1, (size_t)bpr * (size_t)h);
    if (!s->data) { free(s); return NULL; }
    s->rc = 1; s->id = g_next_id++;
    return s;
}
void *IOSurfaceRetain(void *p) { if (p) ((IOSurf*)p)->rc++; return p; }
void IOSurfaceRelease(void *p) {
    if (!p) return;
    IOSurf *s = (IOSurf*)p;
    if (--s->rc > 0) return;
    free(s->data); free(s);
}
size_t IOSurfaceGetWidth(void *p) { return p ? (size_t)((IOSurf*)p)->w : 0; }
size_t IOSurfaceGetHeight(void *p) { return p ? (size_t)((IOSurf*)p)->h : 0; }
size_t IOSurfaceGetBytesPerRow(void *p) { return p ? (size_t)((IOSurf*)p)->bpr : 0; }
size_t IOSurfaceGetBytesPerElement(void *p) { return p ? (size_t)((IOSurf*)p)->bpe : 0; }
size_t IOSurfaceGetAllocSize(void *p) { return p ? (size_t)((IOSurf*)p)->bpr * (size_t)((IOSurf*)p)->h : 0; }
size_t IOSurfaceGetWidthOfPlane(void *p, size_t pl) { (void)pl; return IOSurfaceGetWidth(p); }
size_t IOSurfaceGetHeightOfPlane(void *p, size_t pl) { (void)pl; return IOSurfaceGetHeight(p); }
size_t IOSurfaceGetBytesPerRowOfPlane(void *p, size_t pl) { (void)pl; return IOSurfaceGetBytesPerRow(p); }
size_t IOSurfaceGetBaseAddressOfPlane(void *p, size_t pl) { (void)pl; return (size_t)(p ? ((IOSurf*)p)->data : NULL); }
void *IOSurfaceGetBaseAddress(void *p) { return p ? ((IOSurf*)p)->data : NULL; }
size_t IOSurfaceGetPlaneCount(void *p) { (void)p; return 1; }
uint32_t IOSurfaceGetID(void *p) { return p ? ((IOSurf*)p)->id : 0; }
void *IOSurfaceLock(void *p, uint32_t options, uint32_t *seed) {
    if (!p) return NULL;
    IOSurf *s = (IOSurf*)p;
    s->locked = 1;
    if (seed) *seed = s->seed++;
    (void)options;
    return NULL;
}
int IOSurfaceUnlock(void *p, uint32_t options, uint32_t *seed) {
    (void)options; (void)seed;
    if (p) ((IOSurf*)p)->locked = 0;
    return 0;
}
int IOSurfaceIsInUse(void *p) { (void)p; return 0; }
void IOSurfaceIncrementUseCount(void *p) { (void)p; }
void IOSurfaceDecrementUseCount(void *p) { (void)p; }
void IOSurfaceSetValue(void *p, void *key, void *val) { (void)p; (void)key; (void)val; }
void *IOSurfaceCopyValue(void *p, void *key) { (void)p; (void)key; return NULL; }
