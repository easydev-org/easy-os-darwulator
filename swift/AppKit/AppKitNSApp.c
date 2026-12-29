// P28.x: NSApp global — the shared NSApplication instance.  ObjC code binds
// `_NSApp` as a data symbol; initialized lazily from the Swift
// sharedApplication class method.
#include <stddef.h>
void *NSApp;
// Swift mangled: AppKit.NSApplication.sharedApplication() -> NSApplication
extern void *dw_appkit_shared_application(void) __asm__("_$s6AppKit13NSApplicationC17sharedApplicationACyFZ");
__attribute__((constructor)) static void dw_nsapp_init(void) {
    NSApp = dw_appkit_shared_application();
}
