#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *SCNNodeCreate(void) { return calloc(1, 8); }
void *SCNSceneCreate(void) { return calloc(1, 8); }
