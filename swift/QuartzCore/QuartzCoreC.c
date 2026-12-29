// QuartzCore C-level symbols: CADisplayLink/CAMediaTimingFunction helpers,
// CATransform3D math, and the kCA* animation keys.
#include <stddef.h>
#include <stdint.h>
#include <math.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }

typedef struct { double m[16]; } CATransform3D;
const CATransform3D CATransform3DIdentity = {{1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1}};

CATransform3D CATransform3DMakeScale(double sx, double sy, double sz) {
    CATransform3D t = CATransform3DIdentity; t.m[0] = sx; t.m[5] = sy; t.m[10] = sz; return t;
}
CATransform3D CATransform3DMakeTranslation(double tx, double ty, double tz) {
    CATransform3D t = CATransform3DIdentity; t.m[12] = tx; t.m[13] = ty; t.m[14] = tz; return t;
}
CATransform3D CATransform3DMakeRotation(double angle, double x, double y, double z) {
    (void)angle; (void)x; (void)y; (void)z; return CATransform3DIdentity;
}
CATransform3D CATransform3DScale(CATransform3D t, double sx, double sy, double sz) {
    t.m[0] *= sx; t.m[5] *= sy; t.m[10] *= sz; return t;
}
int CATransform3DIsIdentity(CATransform3D t) {
    for (int i = 0; i < 16; i++) if (t.m[i] != CATransform3DIdentity.m[i]) return 0;
    return 1;
}

double CACurrentMediaTime(void) { return 0.0; }

void *kCAContentsFormatRGBA8Uint;
void *kCACornerCurveContinuous;
void *kCAFillModeBackwards;
void *kCAFillRuleEvenOdd;
void *kCAMediaTimingFunctionEaseOut;
void *kCATransition;
void *kCATransitionFade;
void *kCADynamicRangeStandard;
void *CADynamicRangeStandard;
void *kCADynamicRangeHigh;
void *kCADynamicRangeAutomatic;

__attribute__((constructor)) static void dw_qc_c_init(void) {
    kCAContentsFormatRGBA8Uint = mk("RGBA8Uint");
    kCACornerCurveContinuous = mk("continuous");
    kCAFillModeBackwards = mk("backwards");
    kCAFillRuleEvenOdd = mk("evenOdd");
    kCAMediaTimingFunctionEaseOut = mk("easeOut");
    kCATransition = mk("transition");
    kCATransitionFade = mk("fade");
    kCADynamicRangeStandard = mk("standard");
    CADynamicRangeStandard = mk("standard");
    kCADynamicRangeHigh = mk("high");
    kCADynamicRangeAutomatic = mk("automatic");
}
