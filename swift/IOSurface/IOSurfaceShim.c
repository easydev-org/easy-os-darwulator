#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
typedef struct { int w, h, bpr; void *data; } IOSurf;
void *IOSurfaceCreate(void *props) {
    IOSurf *s = (IOSurf*)calloc(1, sizeof(IOSurf));
    s->w = 64; s->h = 64; s->bpr = 64 * 4; s->data = calloc(1, 64 * 64 * 4);
    return s;
}
void *IOSurfaceRetain(void *s) { return s; }
void IOSurfaceRelease(void *s) { if (s) { free(((IOSurf*)s)->data); free(s); } }
size_t IOSurfaceGetWidth(void *s) { return s ? ((IOSurf*)s)->w : 0; }
size_t IOSurfaceGetHeight(void *s) { return s ? ((IOSurf*)s)->h : 0; }
size_t IOSurfaceGetBytesPerRow(void *s) { return s ? ((IOSurf*)s)->bpr : 0; }
void *IOSurfaceGetBaseAddress(void *s) { return s ? ((IOSurf*)s)->data : NULL; }
void *IOSurfaceLock(void *s, uint32_t o, void *seed) { return NULL; }
int IOSurfaceUnlock(void *s, uint32_t o, void *seed) { return 0; }
uint32_t IOSurfaceGetID(void *s) { return (uint32_t)(uintptr_t)s; }
