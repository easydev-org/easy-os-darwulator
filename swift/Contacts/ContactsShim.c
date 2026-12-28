#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *CNContactStoreCreate(void) { return calloc(1, 8); }
void *CNContactFetchRequestCreate(void *keys) { return calloc(1, 8); }
