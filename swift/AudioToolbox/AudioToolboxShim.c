#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
int AudioComponentFindNext(void *comp, void *desc) { return 0; }
int AudioComponentInstanceNew(int comp, void **out) { if (out) *out = calloc(1, 8); return 0; }
int AudioComponentInstanceDispose(void *inst) { return 0; }
int AudioQueueNewOutput(void *fmt, void *cb, void *ud, void *rl, void *mode, uint32_t flags, void **out) { return -1; }
int AudioQueueAllocateBuffer(void *q, uint32_t sz, void **out) { return -1; }
int AudioQueueEnqueueBuffer(void *q, void *buf, uint32_t n, void *desc) { return -1; }
int AudioQueueStart(void *q, void *t) { return -1; }
int AudioQueueStop(void *q, int immediate) { return -1; }
int AudioQueueDispose(void *q, int immediate) { return 0; }
int AudioServicesPlaySystemSound(uint32_t id) { return 0; }
