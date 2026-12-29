// CoreGraphics C-level symbols used by GUI apps: CGPath (mutable path with
// elements), CGEvent accessors / event tap (accepted but never delivers
// events), geometry helpers (CGRect*), color spaces and context settings.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

typedef struct { double x, y; } CGPoint;
typedef struct { double w, h; } CGSize;
typedef struct { CGPoint origin; CGSize size; } CGRect;

// ---- CGRect / CGPoint helpers ----
int CGRectIsEmpty(CGRect r) { return r.size.w <= 0 || r.size.h <= 0; }
int CGRectIsNull(CGRect r) { return r.origin.x == INFINITY || r.origin.y == INFINITY; }
int CGRectIsInfinite(CGRect r) { return r.size.w == INFINITY || r.size.h == INFINITY; }
CGRect CGRectNull(void) { CGRect r = {{INFINITY, INFINITY}, {0, 0}}; return r; }
CGRect CGRectInfinite(void) { CGRect r = {{-0.5 * INFINITY, -0.5 * INFINITY}, {INFINITY, INFINITY}}; return r; }
double CGRectGetMinX(CGRect r) { return r.size.w < 0 ? r.origin.x + r.size.w : r.origin.x; }
double CGRectGetMinY(CGRect r) { return r.size.h < 0 ? r.origin.y + r.size.h : r.origin.y; }
double CGRectGetMaxX(CGRect r) { return r.size.w < 0 ? r.origin.x : r.origin.x + r.size.w; }
double CGRectGetMaxY(CGRect r) { return r.size.h < 0 ? r.origin.y : r.origin.y + r.size.h; }
double CGRectGetMidX(CGRect r) { return r.origin.x + r.size.w * 0.5; }
double CGRectGetMidY(CGRect r) { return r.origin.y + r.size.h * 0.5; }
double CGRectGetWidth(CGRect r) { return r.size.w < 0 ? -r.size.w : r.size.w; }
double CGRectGetHeight(CGRect r) { return r.size.h < 0 ? -r.size.h : r.size.h; }
int CGRectEqualToRect(CGRect a, CGRect b) {
    return a.origin.x == b.origin.x && a.origin.y == b.origin.y && a.size.w == b.size.w && a.size.h == b.size.h;
}
CGRect CGRectOffset(CGRect r, double dx, double dy) { r.origin.x += dx; r.origin.y += dy; return r; }
CGRect CGRectInset(CGRect r, double dx, double dy) { r.origin.x += dx; r.origin.y += dy; r.size.w -= 2 * dx; r.size.h -= 2 * dy; return r; }
CGRect CGRectStandardize(CGRect r) {
    if (r.size.w < 0) { r.origin.x += r.size.w; r.size.w = -r.size.w; }
    if (r.size.h < 0) { r.origin.y += r.size.h; r.size.h = -r.size.h; }
    return r;
}
CGRect CGRectIntersection(CGRect a, CGRect b) {
    double x1 = CGRectGetMinX(a) > CGRectGetMinX(b) ? CGRectGetMinX(a) : CGRectGetMinX(b);
    double y1 = CGRectGetMinY(a) > CGRectGetMinY(b) ? CGRectGetMinY(a) : CGRectGetMinY(b);
    double x2 = CGRectGetMaxX(a) < CGRectGetMaxX(b) ? CGRectGetMaxX(a) : CGRectGetMaxX(b);
    double y2 = CGRectGetMaxY(a) < CGRectGetMaxY(b) ? CGRectGetMaxY(a) : CGRectGetMaxY(b);
    CGRect r = {{0, 0}, {0, 0}};
    if (x2 > x1 && y2 > y1) { r.origin.x = x1; r.origin.y = y1; r.size.w = x2 - x1; r.size.h = y2 - y1; }
    else { r = CGRectNull(); }
    return r;
}
CGRect CGRectUnion(CGRect a, CGRect b) {
    double x1 = CGRectGetMinX(a) < CGRectGetMinX(b) ? CGRectGetMinX(a) : CGRectGetMinX(b);
    double y1 = CGRectGetMinY(a) < CGRectGetMinY(b) ? CGRectGetMinY(a) : CGRectGetMinY(b);
    double x2 = CGRectGetMaxX(a) > CGRectGetMaxX(b) ? CGRectGetMaxX(a) : CGRectGetMaxX(b);
    double y2 = CGRectGetMaxY(a) > CGRectGetMaxY(b) ? CGRectGetMaxY(a) : CGRectGetMaxY(b);
    CGRect r = {{x1, y1}, {x2 - x1, y2 - y1}};
    return r;
}
int CGRectIntersectsRect(CGRect a, CGRect b) { return !CGRectIsNull(CGRectIntersection(a, b)); }
int CGRectContainsPoint(CGRect r, CGPoint p) {
    return p.x >= CGRectGetMinX(r) && p.x <= CGRectGetMaxX(r) && p.y >= CGRectGetMinY(r) && p.y <= CGRectGetMaxY(r);
}
int CGRectContainsRect(CGRect a, CGRect b) {
    return CGRectGetMinX(a) <= CGRectGetMinX(b) && CGRectGetMaxX(a) >= CGRectGetMaxX(b)
        && CGRectGetMinY(a) <= CGRectGetMinY(b) && CGRectGetMaxY(a) >= CGRectGetMaxY(b);
}
void CGRectDivide(CGRect r, CGRect *slice, CGRect *remainder, double amount, int fromEdge) {
    CGRect s = r, rem = r;
    switch (fromEdge) {
    case 0: s.size.w = amount; rem.origin.x += amount; rem.size.w -= amount; break;      // MinX
    case 1: s.size.w = amount; s.origin.x += r.size.w - amount; rem.size.w -= amount; break; // MaxX
    case 2: s.size.h = amount; rem.origin.y += amount; rem.size.h -= amount; break;      // MinY
    default: s.size.h = amount; s.origin.y += r.size.h - amount; rem.size.h -= amount; break;
    }
    if (slice) *slice = s;
    if (remainder) *remainder = rem;
}
int NSPointInRect(CGPoint p, CGRect r) { return CGRectContainsPoint(r, p); }

// ---- CGPath ----
typedef struct { int type; CGPoint p[3]; } CGPathElem;
typedef struct { CGPathElem *elems; int count, cap; } CGPathImpl;
typedef CGPathImpl *CGMutablePathRef;

CGMutablePathRef CGPathCreateMutable(void) { return (CGPathImpl *)calloc(1, sizeof(CGPathImpl)); }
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
    (void)transform; CGPoint a = {x, y}, z = {0, 0}; cgpath_add(path, 0, a, z, z);
}
void CGPathAddLineToPoint(CGPathImpl *path, const void *transform, double x, double y) {
    (void)transform; CGPoint a = {x, y}, z = {0, 0}; cgpath_add(path, 1, a, z, z);
}
void CGPathAddCurveToPoint(CGPathImpl *path, const void *transform, double cx1, double cy1, double cx2, double cy2, double x, double y) {
    (void)transform; CGPoint a = {cx1, cy1}, b = {cx2, cy2}, c = {x, y}; cgpath_add(path, 4, a, b, c);
}
void CGPathAddQuadCurveToPoint(CGPathImpl *path, const void *transform, double cx, double cy, double x, double y) {
    (void)transform; CGPoint a = {cx, cy}, b = {x, y}, z = {0, 0}; cgpath_add(path, 3, a, b, z);
}
void CGPathCloseSubpath(CGPathImpl *path) { CGPoint z = {0, 0}; cgpath_add(path, 2, z, z, z); }
void CGPathRelease(CGPathImpl *path) { if (path) { free(path->elems); free(path); } }
void CGPathRetain(CGPathImpl *path) { (void)path; }
CGMutablePathRef CGPathCreateWithRect(CGRect r, const void *transform) {
    CGMutablePathRef p = CGPathCreateMutable();
    CGPathMoveToPoint(p, transform, CGRectGetMinX(r), CGRectGetMinY(r));
    CGPathAddLineToPoint(p, transform, CGRectGetMaxX(r), CGRectGetMinY(r));
    CGPathAddLineToPoint(p, transform, CGRectGetMaxX(r), CGRectGetMaxY(r));
    CGPathAddLineToPoint(p, transform, CGRectGetMinX(r), CGRectGetMaxY(r));
    CGPathCloseSubpath(p);
    return p;
}
CGMutablePathRef CGPathCreateWithRoundedRect(CGRect r, double cw, double ch, const void *transform) {
    (void)cw; (void)ch;
    return CGPathCreateWithRect(r, transform);
}

// ---- CGEvent ----
int CGEventGetType(void *event) { return event ? 0 : 0; }
uint64_t CGEventGetFlags(void *event) { (void)event; return 0; }
int64_t CGEventGetIntegerValueField(void *event, int field) { (void)event; (void)field; return 0; }
double CGEventSourceSecondsSinceLastEventType(int stateID, int eventType) { (void)stateID; (void)eventType; return 100.0; }
double CGEventGetTimestamp(void *event) { (void)event; return 0; }
CGPoint CGEventGetLocation(void *event) { (void)event; CGPoint p = {0, 0}; return p; }
void CGEventSetLocation(void *event, CGPoint p) { (void)event; (void)p; }
typedef int (*CGEventTapCallBack)(void *proxy, int type, void *event, void *userInfo);
void *CGEventTapCreate(int tap, int place, int options, uint64_t eventsOfInterest, CGEventTapCallBack cb, void *userInfo) {
    (void)tap; (void)place; (void)options; (void)eventsOfInterest; (void)cb; (void)userInfo;
    return NULL;
}
void *CGEventTapCreateForPid(int pid, int place, int options, uint64_t eventsOfInterest, CGEventTapCallBack cb, void *userInfo) {
    (void)pid; return CGEventTapCreate(0, place, options, eventsOfInterest, cb, userInfo);
}
void CGEventTapEnable(void *tap, int enable) { (void)tap; (void)enable; }

// ---- CGBitmapContext / color space / context settings ----
void *CGBitmapContextCreate(void *data, size_t w, size_t h, size_t bpc, size_t bpr, void *space, uint32_t bitmapInfo) {
    (void)data; (void)w; (void)h; (void)bpc; (void)bpr; (void)space; (void)bitmapInfo;
    return NULL;
}
void *CGColorSpaceCreateDeviceRGB(void) { return (void *)1; }
void CGContextSetShouldSmoothFonts(void *ctx, int flag) { (void)ctx; (void)flag; }
void CGContextSetInterpolationQuality(void *ctx, int q) { (void)ctx; (void)q; }

// ---- Window list / session / cursor ----
void *CGWindowListCopyWindowInfo(uint32_t opt, uint32_t rel) { (void)opt; (void)rel; return NULL; }
void *CGWindowListCreateDescriptionFromArray(void *arr) { (void)arr; return NULL; }
void *CGSessionCopyCurrentDictionary(void) { return NULL; }
int CGPreflightScreenCaptureAccess(void) { return 0; }
int CGRequestScreenCaptureAccess(void) { return 0; }
int CGWarpMouseCursorPosition(CGPoint p) { (void)p; return 0; }
void *CGRectCreateDictionaryRepresentation(CGRect r) { (void)r; return NULL; }

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }
void *kCGWindowAlpha, *kCGWindowBounds, *kCGWindowIsOnscreen, *kCGWindowLayer;
void *kCGWindowNumber, *kCGWindowOwnerName, *kCGWindowOwnerPID;
__attribute__((constructor)) static void dw_cg_const_init(void) {
    kCGWindowAlpha = mk("kCGWindowAlpha");
    kCGWindowBounds = mk("kCGWindowBounds");
    kCGWindowIsOnscreen = mk("kCGWindowIsOnscreen");
    kCGWindowLayer = mk("kCGWindowLayer");
    kCGWindowNumber = mk("kCGWindowNumber");
    kCGWindowOwnerName = mk("kCGWindowOwnerName");
    kCGWindowOwnerPID = mk("kCGWindowOwnerPID");
}
