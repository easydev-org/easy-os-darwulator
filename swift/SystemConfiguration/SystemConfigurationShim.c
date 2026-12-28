#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
void *SCNetworkReachabilityCreateWithName(void *alloc, const char *host) { return calloc(1, 8); }
void *SCNetworkReachabilityCreateWithAddress(void *alloc, const void *addr) { return calloc(1, 8); }
int SCNetworkReachabilityGetFlags(void *t, uint32_t *flags) { if (flags) *flags = 2; return 1; }
int SCNetworkReachabilitySetCallback(void *t, void *cb, void *ctx) { return 1; }
int SCNetworkReachabilityScheduleWithRunLoop(void *t, void *rl, void *mode) { return 1; }
int SCNetworkReachabilityUnscheduleFromRunLoop(void *t, void *rl, void *mode) { return 1; }
void *SCDynamicStoreCreate(void *alloc, void *name, void *cb, void *ctx) { return calloc(1, 8); }
void *SCDynamicStoreCopyProxies(void *store) { return calloc(1, 8); }
void *SCDynamicStoreCopyValue(void *store, void *key) { return NULL; }
