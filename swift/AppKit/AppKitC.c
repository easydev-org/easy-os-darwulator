// AppKit C-level symbols: drawing helpers, beep, NSApplicationMain, the zero
// geometry constants and accessibility notification functions.
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>

typedef struct { double x, y; } CGPoint;
typedef struct { double w, h; } CGSize;
typedef struct { CGPoint origin; CGSize size; } CGRect;
typedef struct { double top, left, bottom, right; } NSEdgeInsets;

// Zero geometry constants (data symbols, 32 bytes each).
const CGRect NSZeroRect = {{0, 0}, {0, 0}};
const CGPoint NSZeroPoint = {0, 0};
const CGSize NSZeroSize = {0, 0};
const NSEdgeInsets NSEdgeInsetsZero = {0, 0, 0, 0};

// Swift: AppKit.NSApplication.sharedApplication() -> NSApplication
extern void *dw_appkit_shared_application(void) __asm__("_$s6AppKit13NSApplicationC17sharedApplicationACyFZ");
// Swift: AppKit.NSApplication.run()
extern void dw_appkit_run(void *app) __asm__("_$s6AppKit13NSApplicationC3runyyF");

void NSRectFill(CGRect r) { (void)r; }

int NSIsEmptyRect(CGRect r) { return r.size.w <= 0 || r.size.h <= 0; }

CGRect NSIntersectionRect(CGRect a, CGRect b) {
    double x1 = a.origin.x > b.origin.x ? a.origin.x : b.origin.x;
    double y1 = a.origin.y > b.origin.y ? a.origin.y : b.origin.y;
    double x2a = a.origin.x + a.size.w, x2b = b.origin.x + b.size.w;
    double y2a = a.origin.y + a.size.h, y2b = b.origin.y + b.size.h;
    double x2 = x2a < x2b ? x2a : x2b, y2 = y2a < y2b ? y2a : y2b;
    CGRect r;
    if (x2 > x1 && y2 > y1) { r.origin.x = x1; r.origin.y = y1; r.size.w = x2 - x1; r.size.h = y2 - y1; }
    else { r.origin.x = 0; r.origin.y = 0; r.size.w = 0; r.size.h = 0; }
    return r;
}

void NSBeep(void) { fputc('\a', stderr); }

void NSDrawThreePartImage(CGRect rect, void *img1, void *img2, void *img3, int vertical, int op, int hints) {
    (void)rect; (void)img1; (void)img2; (void)img3; (void)vertical; (void)op; (void)hints;
}

int NSApplicationMain(int argc, char **argv) {
    (void)argc; (void)argv;
    void *app = dw_appkit_shared_application();
    if (app) dw_appkit_run(app);
    return 0;
}

void NSAccessibilityPostNotification(void *element, void *notification) { (void)element; (void)notification; }
void NSAccessibilityPostNotificationWithUserInfo(void *element, void *notification, void *info) { (void)element; (void)notification; (void)info; }
