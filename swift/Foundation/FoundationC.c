// Foundation C-level symbols that ObjC apps bind directly: NSLog, selector
// conversion, geometry string helpers, global string constants (attributes,
// notification names, error domains, binding keys) and a few class symbols.
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
extern void *CFStringCreateWithFormat(void *alloc, void *fmt, ...);
extern void *NSClassFromString(void *name);
extern void *objc_getClass(const char *name);

static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }

// ---- selector / string helpers ----
void *NSSelectorFromString(void *str) {
    if (!str) return NULL;
    char buf[512];
    if (CFStringGetCString(str, buf, sizeof buf, 0x08000100)) {
        char *d = strdup(buf);
        return d;
    }
    return NULL;
}

void *NSStringFromSelector(void *sel) {
    return mk(sel ? (const char *)sel : "");
}

void *NSStringFromPoint(double x, double y) {
    char buf[128];
    snprintf(buf, sizeof buf, "{%g, %g}", x, y);
    return mk(buf);
}

void *NSStringFromSize(double w, double h) {
    char buf[128];
    snprintf(buf, sizeof buf, "{%g, %g}", w, h);
    return mk(buf);
}

void *NSStringFromRect(double x, double y, double w, double h) {
    char buf[192];
    snprintf(buf, sizeof buf, "{{%g, %g}, {%g, %g}}", x, y, w, h);
    return mk(buf);
}

// ---- NSLog ----
void NSLog(void *fmt, ...) {
    char buf[1024];
    if (fmt && CFStringGetCString(fmt, buf, sizeof buf, 0x08000100)) {
        fputs(buf, stderr);
        fputc('\n', stderr);
    }
}

// ---- global string constants ----
void *NSFontAttributeName;
void *NSForegroundColorAttributeName;
void *NSParagraphStyleAttributeName;
void *NSLocalizedDescriptionKey;
void *NSLocalizedFailureReasonErrorKey;
void *NSCocoaErrorDomain;
void *NSInternalInconsistencyException;
void *NSInvalidArgumentException;
void *NSContentObjectBinding;
void *NSValueBinding;
void *NSObservedKeyPathKey;
void *NSObservedObjectKey;
void *NSOptionsKey;
void *NSValueTransformerBindingOption;
void *NSValueTransformerNameBindingOption;
void *NSIsControllerMarker;
void *NSNoSelectionMarker;
void *NSViewNoIntrinsicMetric;
void *NSRunLoopCommonModes;
void *NSAccessibilityButtonRole;
void *NSAccessibilityLayoutChangedNotification;
void *NSAccessibilityTitleChangedNotification;
void *NSAccessibilityUIElementsKey;
void *NSAccessibilityValueChangedNotification;
void *NSAppearanceNameAqua;
void *NSAppearanceNameDarkAqua;
void *NSAppearanceNameVibrantDark;
void *NSAppearanceNameVibrantLight;
void *NSControlTintDidChangeNotification;
void *NSWindowDidResignKeyNotification;
void *NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification;
void *NSWorkspaceDidActivateApplicationNotification;
void *NSApplicationDidBecomeActiveNotification;
void *NSFileOwnerAccountID;
void *NSFileGroupOwnerAccountID;
void *NSFileModificationDate;
void *NSFilePosixPermissions;
void *NSFileSize;
void *NSFileType;
void *NSFileTypeDirectory;
void *NSFileTypeRegular;
void *NSLocalizedRecoveryOptionsErrorKey;
void *NSLocalizedRecoverySuggestionErrorKey;
void *NSMultipleUnderlyingErrorsKey;
void *NSUnderlyingErrorKey;
void *NSPOSIXErrorDomain;
void *NSURLErrorFailingURLErrorKey;
void *NSPresentationIntentAttributeName;
void *NSImageNameApplicationIcon;
void *NSFontWeightRegular;
void *NSIsNilTransformerName;
void *NSIsNotNilTransformerName;
void *NSUnarchiveFromDataTransformerName;
void *NSKeyedUnarchiveFromDataTransformerName;
void *NSNegateBooleanTransformerName;
void *NSIsNotNilTransformerName2;
void *NSURLSessionTransferSizeUnknown;
void *NSSecureUnarchiveFromDataTransformerName;
// Empty NSArray/NSDictionary singletons bound by Swift/ObjC code.
void *NSArray0__struct __asm__("___NSArray0__struct");
void *NSDictionary0__struct __asm__("___NSDictionary0__struct");

__attribute__((constructor)) static void dw_fnd_c_init(void) {
    NSFontAttributeName = mk("NSFont");
    NSForegroundColorAttributeName = mk("NSColor");
    NSParagraphStyleAttributeName = mk("NSParagraphStyle");
    NSLocalizedDescriptionKey = mk("NSLocalizedDescription");
    NSLocalizedFailureReasonErrorKey = mk("NSLocalizedFailureReason");
    NSCocoaErrorDomain = mk("NSCocoaErrorDomain");
    NSInternalInconsistencyException = mk("NSInternalInconsistencyException");
    NSInvalidArgumentException = mk("NSInvalidArgumentException");
    NSContentObjectBinding = mk("NSContentObjectBinding");
    NSValueBinding = mk("NSValueBinding");
    NSObservedKeyPathKey = mk("NSObservedKeyPath");
    NSObservedObjectKey = mk("NSObservedObject");
    NSOptionsKey = mk("NSOptions");
    NSValueTransformerBindingOption = mk("NSValueTransformerBindingOption");
    NSValueTransformerNameBindingOption = mk("NSValueTransformerNameBindingOption");
    NSIsControllerMarker = mk("NSIsControllerMarker");
    NSNoSelectionMarker = mk("NSNoSelectionMarker");
    NSViewNoIntrinsicMetric = mk("NSViewNoIntrinsicMetric");
    NSRunLoopCommonModes = mk("kCFRunLoopCommonModes");
    NSAccessibilityButtonRole = mk("AXButton");
    NSAccessibilityLayoutChangedNotification = mk("AXLayoutChanged");
    NSAccessibilityTitleChangedNotification = mk("AXTitleChanged");
    NSAccessibilityUIElementsKey = mk("AXUIElements");
    NSAccessibilityValueChangedNotification = mk("AXValueChanged");
    NSAppearanceNameAqua = mk("NSAppearanceNameAqua");
    NSAppearanceNameDarkAqua = mk("NSAppearanceNameDarkAqua");
    NSAppearanceNameVibrantDark = mk("NSAppearanceNameVibrantDark");
    NSAppearanceNameVibrantLight = mk("NSAppearanceNameVibrantLight");
    NSControlTintDidChangeNotification = mk("NSControlTintDidChangeNotification");
    NSWindowDidResignKeyNotification = mk("NSWindowDidResignKeyNotification");
    NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification = mk("NSWorkspaceAccessibilityDisplayOptionsDidChangeNotification");
    NSWorkspaceDidActivateApplicationNotification = mk("NSWorkspaceDidActivateApplicationNotification");
    NSApplicationDidBecomeActiveNotification = mk("NSApplicationDidBecomeActiveNotification");
    NSFileOwnerAccountID = mk("NSFileOwnerAccountID");
    NSFileGroupOwnerAccountID = mk("NSFileGroupOwnerAccountID");
    NSFileModificationDate = mk("NSFileModificationDate");
    NSFilePosixPermissions = mk("NSFilePosixPermissions");
    NSFileSize = mk("NSFileSize");
    NSFileType = mk("NSFileType");
    NSFileTypeDirectory = mk("NSFileTypeDirectory");
    NSFileTypeRegular = mk("NSFileTypeRegular");
    NSLocalizedRecoveryOptionsErrorKey = mk("NSLocalizedRecoveryOptions");
    NSLocalizedRecoverySuggestionErrorKey = mk("NSLocalizedRecoverySuggestion");
    NSMultipleUnderlyingErrorsKey = mk("NSMultipleUnderlyingErrors");
    NSUnderlyingErrorKey = mk("NSUnderlyingError");
    NSPOSIXErrorDomain = mk("NSPOSIXErrorDomain");
    NSURLErrorFailingURLErrorKey = mk("NSURLErrorFailingURL");
    NSPresentationIntentAttributeName = mk("NSPresentationIntent");
    NSImageNameApplicationIcon = mk("NSApplicationIcon");
    NSFontWeightRegular = mk("0.0");
    NSIsNilTransformerName = mk("NSIsNil");
    NSIsNotNilTransformerName = mk("NSIsNotNil");
    NSUnarchiveFromDataTransformerName = mk("NSUnarchiveFromData");
    NSKeyedUnarchiveFromDataTransformerName = mk("NSKeyedUnarchiveFromData");
    NSNegateBooleanTransformerName = mk("NSNegateBoolean");
    NSURLSessionTransferSizeUnknown = mk("-1");
    NSSecureUnarchiveFromDataTransformerName = mk("NSSecureUnarchiveFromData");
    // NSArray0/NSDictionary0: call the Swift NSArray()/NSDictionary() initialisers
    // via the shared class symbols (empty singletons; nil if classes absent).
    {
        extern void *objc_getClass(const char *);
        extern void *objc_msgSend(void *, const char *, ...);
        void *ac = objc_getClass("NSArray");
        if (ac) {
            void *a = objc_msgSend(ac, "alloc", NULL);
            if (a) NSArray0__struct = objc_msgSend(a, "init", NULL);
        }
        void *dc = objc_getClass("NSDictionary");
        if (dc) {
            void *d = objc_msgSend(dc, "alloc", NULL);
            if (d) NSDictionary0__struct = objc_msgSend(d, "init", NULL);
        }
    }
}

// ---- misc Foundation functions (Sparkle / KeyCastr) ----
void *NSHomeDirectoryForUser(void *user) { (void)user; return mk("/root"); }
void *NSUserName(void) { return mk("root"); }
void *NSFullUserName(void) { return mk("root"); }
