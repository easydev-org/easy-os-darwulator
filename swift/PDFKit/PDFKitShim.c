#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
void *PDFDocumentCreateWithURL(void *url) { return calloc(1, 8); }
void *PDFDocumentCreateWithData(void *data) { return calloc(1, 8); }
long PDFDocumentGetPageCount(void *doc) { return 0; }
