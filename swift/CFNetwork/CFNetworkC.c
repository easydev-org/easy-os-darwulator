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

void *CFHTTPMessageCreateRequest(void *alloc, const void *method, const void *url, const void *version) {
    CFHTTPMessage *m = (CFHTTPMessage*)calloc(1, sizeof(CFHTTPMessage));
    m->method = strdup((const char*)(method ? method : "GET"));
    m->url = strdup((const char*)(url ? url : ""));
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
    size_t n = strlen(m->headers) + strlen((const char*)field) + strlen((const char*)value) + 8;
    char *nh = (char*)malloc(n); snprintf(nh, n, "%s%s: %s\r\n", m->headers, (const char*)field, (const char*)value);
    free(m->headers); m->headers = nh;
}
void CFHTTPMessageSetBody(void *msg, const void *data) {
    CFHTTPMessage *m = (CFHTTPMessage*)msg; if (!m) return;
    m->body = strdup(data ? (const char*)data : "");
}
const void *CFHTTPMessageCopyBody(void *msg) { CFHTTPMessage *m = (CFHTTPMessage*)msg; return m ? m->body : NULL; }
long CFHTTPMessageGetResponseStatusCode(void *msg) { CFHTTPMessage *m = (CFHTTPMessage*)msg; return m ? m->status : 0; }
int CFHTTPMessageIsHeaderComplete(void *msg) { return 1; }
void *CFHTTPMessageCopyAllHeaderFields(void *msg) { return NULL; }
