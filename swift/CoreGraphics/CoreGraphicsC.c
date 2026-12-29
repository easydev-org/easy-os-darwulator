// CoreGraphics C-level symbols used by GUI apps: CGPath (mutable path with
// elements), CGEvent accessors / event tap (accepted but never delivers
// events), and context font smoothing.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct { double x, y; } CGPoint;

typedef struct { int type; CGPoint p[3]; } CGPathElem;

typedef struct {
    CGPathElem *elems;
    int count, cap;
} CGPathImpl;

typedef CGPathImpl *CGMutablePathRef;

CGMutablePathRef CGPathCreateMutable(void) {
    CGPathImpl *p = (CGPathImpl *)calloc(1, sizeof(CGPathImpl));
    return p;
}

static void cgpath_add(CGPathImpl *p, int type, CGPoint a, CGPoint b, CGPoint c) {
    if (!p) return;
    if (p->count == p->cap) {
        p->cap = p->cap ? p->cap * 2 : 8;
        p->elems = (CGPathElem *)realloc(p->elems, (size_t)p->cap * sizeof(CGPathElem));
    }
    CGPathElem *e = &p->elems[p->count++];
    e->type = type; e->p[0] = a; e->p[1] = b; e->p[2] = c;
}

void CGPathMoveToPoint(CGPathImpl *path, const void *transform, double x, double y) {
    (void)transform; CGPoint a = {x, y}, z = {0, 0};
    cgpath_add(path, 0, a, z, z);
}
void CGPathAddLineToPoint(CGPathImpl *path, const void *transform, double x, double y) {
    (void)transform; CGPoint a = {x, y}, z = {0, 0};
    cgpath_add(path, 1, a, z, z);
}
void CGPathAddCurveToPoint(CGPathImpl *path, const void *transform, double cx1, double cy1, double cx2, double cy2, double x, double y) {
    (void)transform; CGPoint a = {cx1, cy1}, b = {cx2, cy2}, c = {x, y};
    cgpath_add(path, 4, a, b, c);
}
void CGPathAddQuadCurveToPoint(CGPathImpl *path, const void *transform, double cx, double cy, double x, double y) {
    (void)transform; CGPoint a = {cx, cy}, b = {x, y}, z = {0, 0};
    cgpath_add(path, 3, a, b, z);
}
void CGPathCloseSubpath(CGPathImpl *path) {
    CGPoint z = {0, 0};
    cgpath_add(path, 2, z, z, z);
}
void CGPathRelease(CGPathImpl *path) {
    if (!path) return;
    free(path->elems); free(path);
}
void CGPathRetain(CGPathImpl *path) { (void)path; }

// ---- CGEvent ----
int CGEventGetType(void *event) { return event ? 0 : 0; }
uint64_t CGEventGetFlags(void *event) { (void)event; return 0; }
int64_t CGEventGetIntegerValueField(void *event, int field) { (void)event; (void)field; return 0; }
double CGEventSourceSecondsSinceLastEventType(int stateID, int eventType) { (void)stateID; (void)eventType; return 100.0; }

typedef int (*CGEventTapCallBack)(void *proxy, int type, void *event, void *userInfo);

void *CGEventTapCreate(int tap, int place, int options, uint64_t eventsOfInterest, CGEventTapCallBack cb, void *userInfo) {
    (void)tap; (void)place; (void)options; (void)eventsOfInterest; (void)cb; (void)userInfo;
    // Event taps are not supported: return NULL (apps check and fall back).
    return NULL;
}
void CGEventTapEnable(void *tap, int enable) { (void)tap; (void)enable; }

// ---- CGContext ----
void CGContextSetShouldSmoothFonts(void *ctx, int flag) { (void)ctx; (void)flag; }
