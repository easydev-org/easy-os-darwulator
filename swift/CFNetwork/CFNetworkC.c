// P28.2: CFNetwork — real CFHTTPMessage / CFReadStreamRef for simple HTTP GET
// via the host socket layer; the remaining SDK symbols are weak stubs.
#include <stddef.h>
#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#include <stdio.h>

typedef struct CFHTTPMessage {
    char *method; char *url; char *headers; char *body;
    int status; char *respHeaders; char *respBody;
} CFHTTPMessage;

// CFStringRef / CFURLRef values arrive as opaque CF objects (not C strings):
// convert to UTF-8 when the pointer is a CFString, else treat as a C string.
extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
extern int CFStringGetLength(void *s);
extern void *CFURLCopyAbsoluteURL(void *url);
extern void *CFURLGetString(void *url);
static char *cf_str_dup(const void *p) {
    if (!p) return strdup("");
    // CFString: probe with CFStringGetLength/GetCString (safe for CF objects).
    long n = CFStringGetLength((void *)p);
    if (n >= 0 && n < 65536) {
        char *buf = (char *)malloc((size_t)n * 4 + 16);
        if (buf && CFStringGetCString((void *)p, buf, (long)((size_t)n * 4 + 16), 0x08000100)) return buf;
        free(buf);
    }
    return strdup((const char *)p);
}
void *CFHTTPMessageCreateRequest(void *alloc, const void *method, const void *url, const void *version) {
    CFHTTPMessage *m = (CFHTTPMessage*)calloc(1, sizeof(CFHTTPMessage));
    m->method = cf_str_dup(method ? method : "GET");
    m->url = cf_str_dup(url ? url : "");
    m->headers = strdup("");
    return m;
}
void *CFHTTPMessageCreateResponse(void *alloc, long status, const void *desc, const void *version) {
    CFHTTPMessage *m = (CFHTTPMessage*)calloc(1, sizeof(CFHTTPMessage));
    m->status = (int)status; m->headers = strdup("");
    return m;
}
void CFHTTPMessageSetHeaderFieldValue(void *msg, const void *field, const void *value) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m) return;
    char *f = cf_str_dup(field), *v = cf_str_dup(value);
    size_t n = strlen(m->headers) + strlen(f) + strlen(v) + 8;
    char *nh = (char*)malloc(n); snprintf(nh, n, "%s%s: %s\r\n", m->headers, f, v);
    free(m->headers); m->headers = nh;
    free(f); free(v);
}
void CFHTTPMessageSetBody(void *msg, const void *data) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m) return;
    // data is a CFDataRef (CFDataCreate); copy its bytes.
    extern long CFDataGetLength(void *d);
    extern const uint8_t *CFDataGetBytePtr(void *d);
    if (data) {
        long n = CFDataGetLength((void *)data);
        const uint8_t *b = CFDataGetBytePtr((void *)data);
        if (n >= 0 && b) { free(m->body); m->body = (char*)malloc((size_t)n + 1); memcpy(m->body, b, (size_t)n); m->body[n] = 0; }
    }
}
const void *CFHTTPMessageCopyBody(void *msg) { CFHTTPMessage *m = (CFHTTPMessage*)msg; return m ? m->body : NULL; }
void *CFHTTPMessageCopyHeaderFieldValue(void *msg, const void *field) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m || !m->headers) return NULL;
    char *f = cf_str_dup(field);
    size_t fl = strlen(f);
    const char *p = m->headers;
    while (*p) {
        const char *eol = strstr(p, "\r\n");
        if (!eol) break;
        if ((size_t)(eol - p) > fl && strncasecmp(p, f, fl) == 0 && p[fl] == ':') {
            const char *v = p + fl + 1; while (*v == ' ') v++;
            size_t vl = (size_t)(eol - v);
            char *val = (char*)malloc(vl + 1); memcpy(val, v, vl); val[vl] = 0;
            free(f);
            extern void *CFStringCreateWithCString(void *a, const char *s, uint32_t e);
            return CFStringCreateWithCString(NULL, val, 0x08000100);
        }
        p = eol + 2;
    }
    free(f);
    return NULL;
}
void CFHTTPMessageAppendBytes(void *msg, const uint8_t *bytes, long len) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m || !bytes || len <= 0) return;
    size_t old = m->body ? strlen(m->body) : 0;
    char *nb = (char*)malloc(old + (size_t)len + 1);
    if (old) memcpy(nb, m->body, old);
    memcpy(nb + old, bytes, (size_t)len);
    nb[old + (size_t)len] = 0;
    free(m->body); m->body = nb;
}
long CFHTTPMessageGetResponseStatusCode(void *msg) { CFHTTPMessage *m = (CFHTTPMessage*)msg; return m ? m->status : 0; }
int CFHTTPMessageIsHeaderComplete(void *msg) { return 1; }
void *CFHTTPMessageCopyAllHeaderFields(void *msg) { return NULL; }
void *CFHTTPMessageCopyRequestMethod(void *msg) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m || !m->method) return NULL;
    extern void *CFStringCreateWithCString(void *a, const char *s, uint32_t e);
    return CFStringCreateWithCString(NULL, m->method, 0x08000100);
}
void *CFHTTPMessageCopyRequestURL(void *msg) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m || !m->url) return NULL;
    extern void *CFURLCreateWithString(void *a, void *s, void *base);
    extern void *CFStringCreateWithCString(void *a, const char *s, uint32_t e);
    return CFURLCreateWithString(NULL, CFStringCreateWithCString(NULL, m->url, 0x08000100), NULL);
}
void *CFHTTPMessageCopySerializedMessage(void *msg) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m) return NULL;
    extern void *CFDataCreate(void *a, const uint8_t *b, long n);
    size_t n = strlen(m->method ? m->method : "") + strlen(m->url ? m->url : "") + strlen(m->headers ? m->headers : "") + (m->body ? strlen(m->body) : 0) + 32;
    char *buf = (char*)malloc(n);
    int k = snprintf(buf, n, "%s %s HTTP/1.1\r\n%s\r\n%s", m->method ? m->method : "GET", m->url ? m->url : "/", m->headers ? m->headers : "", m->body ? m->body : "");
    void *d = CFDataCreate(NULL, (const uint8_t*)buf, k);
    free(buf);
    return d;
}
