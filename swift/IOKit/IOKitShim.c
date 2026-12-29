#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
typedef unsigned int io_object_t;
typedef unsigned int io_service_t;
typedef unsigned int io_iterator_t;
typedef unsigned int io_registry_entry_t;
typedef unsigned int kern_return_t;
typedef unsigned int mach_port_t;
typedef struct IOMainPort { mach_port_t port; } mach_port_t_holder;
int IOMainPort(mach_port_t bootstrap, mach_port_t *out) { if (out) *out = 0; return 0; }
int IOMasterPort(mach_port_t bootstrap, mach_port_t *out) { if (out) *out = 0; return 0; }
io_object_t IOServiceGetMatchingService(mach_port_t mainPort, void *matching) { return 0; }
kern_return_t IOServiceGetMatchingServices(mach_port_t mainPort, void *matching, io_iterator_t *existing) { if (existing) *existing = 0; return 0; }
kern_return_t IOObjectRelease(io_object_t obj) { return 0; }
void *IOServiceMatching(const char *name) { return calloc(1, 8); }
void *IOServiceNameMatching(const char *name) { return calloc(1, 8); }
void *IOBSDNameMatching(mach_port_t mainPort, uint32_t options, const char *bsdName) { return calloc(1, 8); }
void *IORegistryEntryCreateCFProperty(io_registry_entry_t entry, void *key, void *alloc, uint32_t options) { return NULL; }
void *IORegistryEntryCreateCFProperties(io_registry_entry_t entry, void **props, void *alloc, uint32_t options) { if (props) *props = NULL; return NULL; }
int IORegistryEntryGetChildIterator(io_registry_entry_t entry, const char *plane, io_iterator_t *it) { if (it) *it = 0; return 0; }
io_object_t IOIteratorNext(io_iterator_t it) { return 0; }
void *IOPSCopyPowerSourcesInfo(void) { return calloc(1, 8); }
void *IOPSCopyPowerSourcesList(void *blob) { return calloc(1, 8); }
void *IOPSGetPowerSourceDescription(void *blob, void *ps) { return NULL; }
int IOPSGetTimeRemainingEstimate(void) { return -2; }
void *IONotificationPortCreate(mach_port_t mainPort) { return calloc(1, 8); }
void IONotificationPortDestroy(void *port) {}
void IONotificationPortSetDispatchQueue(void *port, void *queue) {}
unsigned int IONotificationPortGetMachPort(void *port) { return 0; }
int IOServiceAddMatchingNotification(void *port, const char *type, void *matching, void *cb, void *ref, io_iterator_t *it) { if (it) *it = 0; return 0; }
void *IOCreatePlugInInterfaceForService(io_service_t service, void *type, void *interfaceType, void ***pluginInterface, void **interface) { return NULL; }
kern_return_t IODestroyPlugInInterface(void *interface) { return 0; }
int IORegistryEntryGetRegistryEntryID(io_registry_entry_t entry, uint64_t *id) { if (id) *id = 0; return 0; }
int IOObjectGetClass(io_object_t obj, char *name) { if (name) strcpy(name, "IOObject"); return 0; }

/* P28.x: IOPMAssertion (power assertions) — accept and hand back a token. */
int IOPMAssertionCreateWithName(void *type, unsigned int level, void *name, unsigned int *id) {
    (void)type; (void)level; (void)name;
    static unsigned int next = 1;
    if (id) *id = next++;
    return 0;
}
int IOPMAssertionCreateWithDescription(void *type, void *name, void *details, void *human, double timeout, void *id) {
    (void)type; (void)name; (void)details; (void)human; (void)timeout; (void)id; return 0;
}
int IOPMAssertionRelease(unsigned int id) { (void)id; return 0; }
int IOPMAssertionCreate(void *type, unsigned int level, unsigned int *id) { (void)type; (void)level; if (id) *id = 1; return 0; }
int IOPMAssertionCreateWithAutoTimeout(void *type, unsigned int level, double timeout, unsigned int *id) { (void)timeout; return IOPMAssertionCreate(type, level, id); }
