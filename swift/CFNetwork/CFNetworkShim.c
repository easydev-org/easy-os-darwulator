#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
extern int dw_net_http_request(const char *url, const char *method, const unsigned char *body, size_t bodyLen, void *out);
typedef struct { int status; unsigned char *body; size_t bodyLen; unsigned char *headers; size_t headersLen; int error; } NetHttpResult;
typedef struct CFStream { unsigned char *buf; size_t len, pos; int status; } CFStream;
extern unsigned char *dw_http_simple_get(const char *url, size_t *out_len);
void *CFReadStreamCreateForHTTPRequest(void *alloc, void *request) {
    CFStream *s = (CFStream*)calloc(1, sizeof(CFStream));
    if (request) {
        const char *url = (const char*)((void**)request)[1];
        if (url) { size_t n = 0; s->buf = dw_http_simple_get(url, &n); s->len = n; }
    }
    return s;
}
void *CFReadStreamCreateForStreamedHTTPRequest(void *alloc, void *request, void *bodyStream) { return calloc(1, sizeof(CFStream)); }
int CFReadStreamOpen(void *stream) { return 1; }
void CFReadStreamClose(void *stream) {}
long CFReadStreamRead(void *stream, uint8_t *buf, long n) {
    CFStream *s = (CFStream*)stream;
    if (!s || s->pos >= s->len) return 0;
    long k = (long)(s->len - s->pos); if (k > n) k = n;
    memcpy(buf, s->buf + s->pos, k); s->pos += k;
    return k;
}
void *CFReadStreamCopyProperty(void *stream, void *key) { return NULL; }
int CFReadStreamSetProperty(void *stream, void *key, void *val) { return 0; }
void CFReadStreamScheduleWithRunLoop(void *stream, void *rl, void *mode) {}
void CFReadStreamUnscheduleFromRunLoop(void *stream, void *rl, void *mode) {}
int CFReadStreamGetStatus(void *stream) { return 0; }
void CFReadStreamSetClient(void *stream, unsigned long ev, void *cb, void *ctx) {}
void *CFNetworkCopySystemProxySettings(void) { return NULL; }
void *CFNetworkCopyProxiesForURL(void *url, void *settings) { return NULL; }
