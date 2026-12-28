#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
int PKPassLibraryIsPassLibraryAvailable(void) { return 0; }
void *PKPassLibraryCreate(void) { return calloc(1, 8); }
