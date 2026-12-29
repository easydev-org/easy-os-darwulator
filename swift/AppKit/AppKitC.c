// AppKit C-level symbols: drawing helpers, beep, NSApplicationMain, the zero
// geometry constants, accessibility constants/functions and workspace /
// notification names.
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <stdio.h>

typedef struct { double x, y; } CGPoint;
typedef struct { double w, h; } CGSize;
typedef struct { CGPoint origin; CGSize size; } CGRect;
typedef struct { double top, left, bottom, right; } NSEdgeInsets;

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }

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

// NOTE: Swift methods on x86_64 take `self` in %r13, not %rdi, so a plain C
// call `run(app)` would hand the method a garbage self.  Dispatch through
// objc_msgSend instead (NSApplication is exposed as an ObjC class).
extern void *objc_msgSend(void *obj, const char *sel, ...);
extern const char *sel_registerName(const char *name);

int NSApplicationMain(int argc, char **argv) {
    (void)argc; (void)argv;
    void *app = dw_appkit_shared_application();
    if (app) objc_msgSend(app, sel_registerName("run"));
    return 0;
}

void NSAccessibilityPostNotification(void *element, void *notification) { (void)element; (void)notification; }
void NSAccessibilityPostNotificationWithUserInfo(void *element, void *notification, void *info) { (void)element; (void)notification; (void)info; }

// ---- accessibility attribute/role/notification string constants ----
void *NSAccessibilityAnnouncementKey;
void *NSAccessibilityAnnouncementRequestedNotification;
void *NSAccessibilityApplicationRole;
void *NSAccessibilityChildrenAttribute;
void *NSAccessibilityCloseButtonAttribute;
void *NSAccessibilityCloseButtonSubrole;
void *NSAccessibilityFocusedWindowAttribute;
void *NSAccessibilityFullScreenButtonAttribute;
void *NSAccessibilityFullScreenButtonSubrole;
void *NSAccessibilityGroupRole;
void *NSAccessibilityHiddenAttribute;
void *NSAccessibilityListRole;
void *NSAccessibilityMainAttribute;
void *NSAccessibilityMinimizedAttribute;
void *NSAccessibilityOrientationAttribute;
void *NSAccessibilityParentAttribute;
void *NSAccessibilityPositionAttribute;
void *NSAccessibilityPriorityKey;
void *NSAccessibilityRoleAttribute;
void *NSAccessibilitySheetRole;
void *NSAccessibilitySizeAttribute;
void *NSAccessibilitySplitterRole;
void *NSAccessibilityStandardWindowSubrole;
void *NSAccessibilityStaticTextRole;
void *NSAccessibilitySubroleAttribute;
void *NSAccessibilitySystemDialogSubrole;
void *NSAccessibilityTabGroupRole;
void *NSAccessibilityTitleAttribute;
void *NSAccessibilityToolbarRole;
void *NSAccessibilityValueAttribute;
void *NSAccessibilityWindowAttribute;
void *NSAccessibilityWindowRole;
void *NSAccessibilityWindowsAttribute;
void *NSAccessibilityZoomButtonSubrole;

// ---- notification names / misc constants ----
void *NSApplicationWillTerminateNotification;
void *NSDefaultRunLoopMode;
void *NSFileTypeSymbolicLink;
void *NSFontWeightMedium;
void *NSHiddenBinding;
void *NSMaxValueBinding;
void *NSTitleBinding;
void *NSViewBoundsDidChangeNotification;
void *NSWorkspaceActiveSpaceDidChangeNotification;
void *NSWorkspaceApplicationKey;
void *NSWorkspaceDidHideApplicationNotification;
void *NSWorkspaceDidLaunchApplicationNotification;
void *NSWorkspaceDidTerminateApplicationNotification;
void *NSWorkspaceScreensDidSleepNotification;
void *NSWorkspaceScreensDidWakeNotification;
void *NSWorkspaceSessionDidBecomeActiveNotification;
void *NSWorkspaceSessionDidResignActiveNotification;
void *NSWorkspaceWillSleepNotification;

__attribute__((constructor)) static void dw_appkit_c_init(void) {
    NSAccessibilityAnnouncementKey = mk("AXAnnouncementKey");
    NSAccessibilityAnnouncementRequestedNotification = mk("NSAccessibilityAnnouncementRequested");
    NSAccessibilityApplicationRole = mk("AXApplication");
    NSAccessibilityChildrenAttribute = mk("AXChildren");
    NSAccessibilityCloseButtonAttribute = mk("AXCloseButton");
    NSAccessibilityCloseButtonSubrole = mk("AXCloseButton");
    NSAccessibilityFocusedWindowAttribute = mk("AXFocusedWindow");
    NSAccessibilityFullScreenButtonAttribute = mk("AXFullScreenButton");
    NSAccessibilityFullScreenButtonSubrole = mk("AXFullScreenButton");
    NSAccessibilityGroupRole = mk("AXGroup");
    NSAccessibilityHiddenAttribute = mk("AXHidden");
    NSAccessibilityListRole = mk("AXList");
    NSAccessibilityMainAttribute = mk("AXMain");
    NSAccessibilityMinimizedAttribute = mk("AXMinimized");
    NSAccessibilityOrientationAttribute = mk("AXOrientation");
    NSAccessibilityParentAttribute = mk("AXParent");
    NSAccessibilityPositionAttribute = mk("AXPosition");
    NSAccessibilityPriorityKey = mk("AXPriority");
    NSAccessibilityRoleAttribute = mk("AXRole");
    NSAccessibilitySheetRole = mk("AXSheet");
    NSAccessibilitySizeAttribute = mk("AXSize");
    NSAccessibilitySplitterRole = mk("AXSplitter");
    NSAccessibilityStandardWindowSubrole = mk("AXStandardWindow");
    NSAccessibilityStaticTextRole = mk("AXStaticText");
    NSAccessibilitySubroleAttribute = mk("AXSubrole");
    NSAccessibilitySystemDialogSubrole = mk("AXSystemDialog");
    NSAccessibilityTabGroupRole = mk("AXTabGroup");
    NSAccessibilityTitleAttribute = mk("AXTitle");
    NSAccessibilityToolbarRole = mk("AXToolbar");
    NSAccessibilityValueAttribute = mk("AXValue");
    NSAccessibilityWindowAttribute = mk("AXWindow");
    NSAccessibilityWindowRole = mk("AXWindow");
    NSAccessibilityWindowsAttribute = mk("AXWindows");
    NSAccessibilityZoomButtonSubrole = mk("AXZoomButton");
    NSApplicationWillTerminateNotification = mk("NSApplicationWillTerminateNotification");
    NSDefaultRunLoopMode = mk("kCFRunLoopDefaultMode");
    NSFileTypeSymbolicLink = mk("NSFileTypeSymbolicLink");
    NSFontWeightMedium = mk("0.23");
    NSHiddenBinding = mk("NSHidden");
    NSMaxValueBinding = mk("NSMaxValue");
    NSTitleBinding = mk("NSTitle");
    NSViewBoundsDidChangeNotification = mk("NSViewBoundsDidChangeNotification");
    NSWorkspaceActiveSpaceDidChangeNotification = mk("NSWorkspaceActiveSpaceDidChangeNotification");
    NSWorkspaceApplicationKey = mk("NSWorkspaceApplicationKey");
    NSWorkspaceDidHideApplicationNotification = mk("NSWorkspaceDidHideApplicationNotification");
    NSWorkspaceDidLaunchApplicationNotification = mk("NSWorkspaceDidLaunchApplicationNotification");
    NSWorkspaceDidTerminateApplicationNotification = mk("NSWorkspaceDidTerminateApplicationNotification");
    NSWorkspaceScreensDidSleepNotification = mk("NSWorkspaceScreensDidSleepNotification");
    NSWorkspaceScreensDidWakeNotification = mk("NSWorkspaceScreensDidWakeNotification");
    NSWorkspaceSessionDidBecomeActiveNotification = mk("NSWorkspaceSessionDidBecomeActiveNotification");
    NSWorkspaceSessionDidResignActiveNotification = mk("NSWorkspaceSessionDidResignActiveNotification");
    NSWorkspaceWillSleepNotification = mk("NSWorkspaceWillSleepNotification");
}
