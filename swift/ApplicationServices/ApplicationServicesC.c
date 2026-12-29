// ApplicationServices C-level symbols: the AXUIElement accessibility API.
// Accessibility inspection is not supported; calls return "not trusted" and
// NULL elements so apps degrade gracefully.
#include <stddef.h>
#include <stdint.h>

int AXIsProcessTrusted(void) { return 0; }
int AXIsProcessTrustedWithOptions(void *options) { (void)options; return 0; }
void *AXUIElementCreateApplication(int pid) { (void)pid; return NULL; }
void *AXUIElementCreateSystemWide(void) { return NULL; }
uint64_t AXUIElementGetTypeID(void) { return 1; }
int AXUIElementGetPid(void *el, int *pid) { (void)el; if (pid) *pid = 0; return -25201; }
int AXUIElementCopyAttributeValue(void *el, void *attr, void **value) { (void)el; (void)attr; if (value) *value = NULL; return -25201; }
int AXUIElementCopyMultipleAttributeValues(void *el, void *attrs, uint64_t opts, void **values) { (void)el; (void)attrs; (void)opts; if (values) *values = NULL; return -25201; }
int AXUIElementIsAttributeSettable(void *el, void *attr, unsigned char *settable) { (void)el; (void)attr; if (settable) *settable = 0; return -25201; }
int AXUIElementSetAttributeValue(void *el, void *attr, void *value) { (void)el; (void)attr; (void)value; return -25201; }
int AXUIElementPerformAction(void *el, void *action) { (void)el; (void)action; return -25201; }
int AXUIElementSetMessagingTimeout(void *el, float timeout) { (void)el; (void)timeout; return 0; }
int AXUIElementCopyElementAtPosition(void *app, float x, float y, void **el) { (void)app; (void)x; (void)y; if (el) *el = NULL; return -25201; }
uint64_t AXValueGetTypeID(void) { return 2; }
int AXValueGetType(void *v) { (void)v; return 0; }
int AXValueGetValue(void *v, int type, void *out) { (void)v; (void)type; (void)out; return 0; }
void *AXValueCreate(int type, const void *value) { (void)type; (void)value; return NULL; }
void *AXObserverCreate(int pid, void *cb, void **out) { (void)pid; (void)cb; if (out) *out = NULL; return NULL; }
int AXObserverAddNotification(void *obs, void *el, void *n, void *ref) { (void)obs; (void)el; (void)n; (void)ref; return -25201; }
void *AXObserverGetRunLoopSource(void *obs) { (void)obs; return NULL; }
int _AXUIElementGetWindow(void *el, uint32_t *wid) { (void)el; if (wid) *wid = 0; return -25201; }
