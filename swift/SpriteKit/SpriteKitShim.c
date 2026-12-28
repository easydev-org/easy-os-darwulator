#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *SKActionCreate(void) { return calloc(1, 8); }
void *SKTextureCreate(void) { return calloc(1, 8); }
