#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *WKWebViewCreateWithConfiguration(void *cfg) { return calloc(1, 8); }
void *WKWebViewConfigurationCreate(void) { return calloc(1, 8); }
void *WKWebsiteDataStoreDefaultDataStore(void) { return calloc(1, 8); }
void *WKWebsiteDataStoreNonPersistentDataStore(void) { return calloc(1, 8); }
