// Carbon / HIToolbox / TIS C symbols used by GUI apps (KeyCastr's keyboard
// input-source handling and hotkey registration).
#include <stddef.h>
#include <stdint.h>
#include <string.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);

static void *mk(const char *s) { return CFStringCreateWithCString(NULL, s, 0x08000100); }

// ---- TIS (Text Input Sources) ----
void *TISCopyCurrentKeyboardLayoutInputSource(void) { return (void *)1; }
void *TISCopyCurrentASCIICapableKeyboardLayoutInputSource(void) { return (void *)1; }
void *TISCopyCurrentKeyboardInputSource(void) { return (void *)1; }
void *TISGetInputSourceProperty(void *source, void *property) {
    (void)source; (void)property;
    return NULL;  // no Unicode key layout data
}
int TISSelectInputSource(void *source) { (void)source; return 0; }

void *kTISNotifySelectedKeyboardInputSourceChanged;
void *kTISPropertyInputSourceID;
void *kTISPropertyUnicodeKeyLayoutData;
void *kTISPropertyLocalizedName;
void *kTISPropertyInputSourceCategory;
void *kTISPropertyInputSourceIsASCIICapable;
void *kTISPropertyInputSourceIsEnabled;
void *kTISPropertyInputSourceIsSelectCapable;

// ---- HIToolbox ----
int LMGetKbdType(void) { return 40; } // ANSI
void *GetEventDispatcherTarget(void) { return NULL; }
int GetEventClass(void *event) { (void)event; return 0; }
int GetEventKind(void *event) { (void)event; return 0; }
int GetEventParameter(void *event, uint32_t name, uint32_t type, void *actualType, uint32_t bufSize, uint32_t *actualSize, void *data) {
    (void)event; (void)name; (void)type; (void)actualType; (void)bufSize; (void)actualSize; (void)data;
    return -50; // paramErr
}
int InstallEventHandler(void *target, void *handler, size_t numTypes, const void *list, void *userData, void **outRef) {
    (void)target; (void)handler; (void)numTypes; (void)list; (void)userData;
    if (outRef) *outRef = (void *)1;
    return 0;
}
int RemoveEventHandler(void *ref) { (void)ref; return 0; }
int RegisterEventHotKey(uint32_t keyCode, uint32_t mods, void *hotKeyID, void *target, uint32_t opts, void **outRef) {
    (void)keyCode; (void)mods; (void)hotKeyID; (void)target; (void)opts;
    if (outRef) *outRef = (void *)1;
    return 0;
}
int UnregisterEventHotKey(void *ref) { (void)ref; return 0; }
void *CopySymbolicHotKeys(void) { return NULL; }

// ---- Process ----
int TransformProcessType(const void *psn, uint32_t type) { (void)psn; (void)type; return 0; }

__attribute__((constructor)) static void dw_carbon_c_init(void) {
    kTISNotifySelectedKeyboardInputSourceChanged = mk("kTISNotifySelectedKeyboardInputSourceChanged");
    kTISPropertyInputSourceID = mk("TISPropertyInputSourceID");
    kTISPropertyUnicodeKeyLayoutData = mk("TISPropertyUnicodeKeyLayoutData");
    kTISPropertyLocalizedName = mk("TISPropertyLocalizedName");
    kTISPropertyInputSourceCategory = mk("TISPropertyInputSourceCategory");
    kTISPropertyInputSourceIsASCIICapable = mk("TISPropertyInputSourceIsASCIICapable");
    kTISPropertyInputSourceIsEnabled = mk("TISPropertyInputSourceIsEnabled");
    kTISPropertyInputSourceIsSelectCapable = mk("TISPropertyInputSourceIsSelectCapable");
}
