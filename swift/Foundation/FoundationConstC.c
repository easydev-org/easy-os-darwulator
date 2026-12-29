// P28.x: Foundation global notification / KVO key string constants as real
// global data symbols (CFStringRef).  Real macOS apps (KeyCastr, Sparkle, ...)
// bind these data symbols directly, so they must be pointer variables
// initialized by a constructor (Mach-O __DATA,__mod_init_func) after
// CoreFoundation is up.
#include <stddef.h>
#include <stdint.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);

static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }

void *NSKeyValueChangeNewKey;
void *NSKeyValueChangeOldKey;
void *NSKeyValueChangeKindKey;
void *NSKeyValueChangeNotificationIsPriorKey;
void *NSKeyValueChangeIndexesKey;
void *NSUserDefaultsDidChangeNotification;
void *NSBundleDidLoadNotification;
void *NSApplicationDidChangeScreenParametersNotification;
void *NSExtensionHostWillEnterBackgroundNotification;
void *NSExtensionHostWillEnterForegroundNotification;

__attribute__((constructor)) static void dw_foundation_constants_init(void) {
    NSKeyValueChangeNewKey = mk("new");
    NSKeyValueChangeOldKey = mk("old");
    NSKeyValueChangeKindKey = mk("kind");
    NSKeyValueChangeNotificationIsPriorKey = mk("notificationIsPrior");
    NSKeyValueChangeIndexesKey = mk("indexes");
    NSUserDefaultsDidChangeNotification = mk("NSUserDefaultsDidChangeNotification");
    NSBundleDidLoadNotification = mk("NSBundleDidLoadNotification");
    NSApplicationDidChangeScreenParametersNotification = mk("NSApplicationDidChangeScreenParametersNotification");
    NSExtensionHostWillEnterBackgroundNotification = mk("NSExtensionHostWillEnterBackgroundNotification");
    NSExtensionHostWillEnterForegroundNotification = mk("NSExtensionHostWillEnterForegroundNotification");
}
