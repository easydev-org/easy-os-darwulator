#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *CIImageColorSpaceFromProperties(void *props) { return NULL; }
void *CIFilterCreate(void *name, void *params) { return NULL; }
void *CIFilterGetName(void *f) { return NULL; }
int CIFormatGetBytesPerRow(void *f, long w) { return 0; }
void *CIContextCreate(void *opts) { return calloc(1, 8); }
void *CIContextCreateCGImage(void *ctx, void *img, void *rect, void *fmt, void *cs) { return NULL; }
void *CIImageCreateWithCGImage(void *img, void *opts) { return calloc(1, 8); }
