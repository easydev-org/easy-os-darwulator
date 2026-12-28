#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *MTKTextureLoaderCreate(void *dev) { return calloc(1, 8); }
void *MTKViewCreate(void) { return calloc(1, 8); }
