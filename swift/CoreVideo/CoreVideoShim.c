#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
typedef struct { void *data; int w, h, bpr, fmt; } CVPixBuf;
void *CVPixelBufferCreate(void *alloc, size_t w, size_t h, uint32_t fmt, void *attrs, void **out) {
    CVPixBuf *b = (CVPixBuf*)calloc(1, sizeof(CVPixBuf));
    b->w = (int)w; b->h = (int)h; b->fmt = (int)fmt; b->bpr = (int)w * 4;
    b->data = calloc(1, (size_t)w * h * 4);
    if (out) *out = b;
    return 0;
}
void *CVPixelBufferRetain(void *b) { return b; }
void CVPixelBufferRelease(void *b) { if (b) { free(((CVPixBuf*)b)->data); free(b); } }
size_t CVPixelBufferGetWidth(void *b) { return b ? ((CVPixBuf*)b)->w : 0; }
size_t CVPixelBufferGetHeight(void *b) { return b ? ((CVPixBuf*)b)->h : 0; }
size_t CVPixelBufferGetBytesPerRow(void *b) { return b ? ((CVPixBuf*)b)->bpr : 0; }
void *CVPixelBufferGetBaseAddress(void *b) { return b ? ((CVPixBuf*)b)->data : NULL; }
uint32_t CVPixelBufferGetPixelFormatType(void *b) { return b ? ((CVPixBuf*)b)->fmt : 0; }
int CVPixelBufferLockBaseAddress(void *b, uint64_t f) { return 0; }
int CVPixelBufferUnlockBaseAddress(void *b, uint64_t f) { return 0; }
void *CVPixelBufferCreateWithBytes(void *alloc, size_t w, size_t h, uint32_t fmt, void *base, size_t bpr, void *rel, void *ctx, void *attrs, void **out) {
    CVPixBuf *b = (CVPixBuf*)calloc(1, sizeof(CVPixBuf));
    b->w = (int)w; b->h = (int)h; b->bpr = (int)bpr; b->fmt = (int)fmt; b->data = base;
    if (out) *out = b;
    return 0;
}
uint32_t CVPixelBufferGetPixelFormatType(void *b);
