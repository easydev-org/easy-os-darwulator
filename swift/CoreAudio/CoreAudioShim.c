#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
int AudioObjectGetPropertyData(uint32_t id, void *addr, uint32_t qsz, void *q, uint32_t *dsz, void *data) { if (dsz) *dsz = 0; return 0; }
int AudioObjectSetPropertyData(uint32_t id, void *addr, uint32_t qsz, void *q, uint32_t dsz, void *data) { return 0; }
int AudioObjectAddPropertyListener(uint32_t id, void *addr, void *proc, void *client) { return 0; }
int AudioObjectRemovePropertyListener(uint32_t id, void *addr, void *proc, void *client) { return 0; }
int AudioObjectGetPropertyDataSize(uint32_t id, void *addr, uint32_t qsz, void *q, uint32_t *dsz) { if (dsz) *dsz = 0; return 0; }
int AudioObjectHasProperty(uint32_t id, void *addr) { return 0; }
int AudioObjectIsPropertySettable(uint32_t id, void *addr, uint8_t *out) { if (out) *out = 0; return 0; }
