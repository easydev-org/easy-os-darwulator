#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
int LSOpenCFURLRef(void *url, void **out) { if (out) *out = NULL; return -10811; }
int LSOpenURLsWithRole(void *urls, uint32_t role, void *asn, void *appUrls, void **psn, long *err) { if (err) *err = -10811; return -10811; }
void *LSCopyDefaultApplicationURLForURL(void *url, uint32_t role, void **err) { return NULL; }
void *LSCopyDefaultApplicationURLForContentType(void *type, uint32_t role, void **err) { return NULL; }
int LSRegisterURL(void *url, int update) { return 0; }
int LSGetApplicationForURL(void *url, uint32_t role, void **appUrl, void **appRef) { return -10811; }
void *UTTypeCreatePreferredIdentifierForTag(void *tagClass, void *tag, void *conformingTo) { return NULL; }
void *UTTypeCopyPreferredTagWithClass(void *uttype, void *tagClass) { return NULL; }
void *UTTypeCopyAllTagsWithClass(void *uttype, void *tagClass, uint32_t opts) { return NULL; }
void *UTTypeCreateAllIdentifiersForTag(void *tagClass, void *tag, void *conformingTo) { return NULL; }
int UTTypeConformsTo(void *t, void *c) { return 0; }
