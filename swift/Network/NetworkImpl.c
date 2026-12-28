// P28.2: Network.framework minimal real implementation — nw_endpoint_create_host,
// nw_parameters_create_secure_tcp, nw_connection_create/start/send/receive/cancel
// over real POSIX sockets, plus dispatch_data_t.
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <unistd.h>
#include <errno.h>
#include <sys/socket.h>
#include <netdb.h>
#include <arpa/inet.h>
#include <sys/types.h>

// Block layout: { isa (0), flags (8), reserved (12), invoke (16), descriptor (24), ... }.
static void *block_invoke(void *blk) { return blk ? ((void**)blk)[2] : NULL; }
// Captured block fields: descriptor at +24, captures start at +32. __block
// variables hold a pointer to a heap block (byref): { isa, flags, size, ... , value }.
// We accept either a byref pointer (first word looks like a block isa) or a
// direct pointer and unwrap when the byref header is present.
static void *byref_val(void *p) {
    if (!p) return NULL;
    void **w = (void**)p;
    // A byref struct has a non-zero isa at word 0 and flags at word 1.
    if ((uintptr_t)w[0] > 0x10000 && (uintptr_t)w[0] != 0x1) return (void*)w[2];
    return p;
}

// ---- dispatch_data_t ----
typedef struct DWData { uint8_t *buf; size_t len; } DWData;
void *dispatch_data_create(const void *buffer, size_t size, void *queue, void *destructor) {
    (void)queue; (void)destructor;
    DWData *d = (DWData*)calloc(1, sizeof(DWData));
    d->buf = (uint8_t*)malloc(size > 0 ? size : 1);
    if (size > 0 && buffer) memcpy(d->buf, buffer, size);
    d->len = size;
    return d;
}
void *dispatch_data_create_empty(void) { return dispatch_data_create(NULL, 0, NULL, NULL); }
void *dispatch_data_create_map(void *d, const void **buf, size_t *size) {
    DWData *s = (DWData*)d;
    if (buf) *buf = s ? s->buf : NULL;
    if (size) *size = s ? s->len : 0;
    return d;
}
void dispatch_data_destructor_free(void *d) { (void)d; }

size_t dispatch_data_get_size(void *d) { return d ? ((DWData*)d)->len : 0; }
const void *dispatch_data_get_bytes(void *d) { return d ? ((DWData*)d)->buf : NULL; }
void *dispatch_data_copy_region(void *d, size_t off, size_t *outOff) {
    DWData *s = (DWData*)d;
    if (!s || off > s->len) return dispatch_data_create_empty();
    if (outOff) *outOff = off;
    return dispatch_data_create(s->buf + off, s->len - off, NULL, NULL);
}
int dispatch_data_apply(void *d, void *block, void *ctx) {
    DWData *s = (DWData*)d;
    if (!s || !block) return 0;
    void (*f)(void*, const void*, size_t, void*) = (void (*)(void*, const void*, size_t, void*))block_invoke(block);
    if (f) f(block, s->buf, s->len, ctx);
    return 1;
}
void *dispatch_data_create_concat(void *a, void *b) {
    DWData *x = (DWData*)a, *y = (DWData*)b;
    size_t la = x ? x->len : 0, lb = y ? y->len : 0;
    uint8_t *p = (uint8_t*)malloc(la + lb + 1);
    if (x) memcpy(p, x->buf, la);
    if (y) memcpy(p + la, y->buf, lb);
    DWData *d = (DWData*)calloc(1, sizeof(DWData));
    d->buf = p; d->len = la + lb;
    return d;
}
void dw_data_free(void *d) { DWData *s = (DWData*)d; if (s) { free(s->buf); free(s); } }

// ---- nw types ----
typedef struct DWEndpoint { char host[256]; char port[16]; } DWEndpoint;
typedef struct DWParameters { int secure; } DWParameters;
typedef struct DWConn {
    int fd;
    int state;            // 1=ready, 3=waiting, 4=failed, 5=cancelled
    int started;
    void *state_handler;
    void *queue;
} DWConn;

void *nw_endpoint_create_host(const char *host, const char *port) {
    DWEndpoint *e = (DWEndpoint*)calloc(1, sizeof(DWEndpoint));
    if (host) { strncpy(e->host, host, sizeof(e->host) - 1); }
    if (port) { strncpy(e->port, port, sizeof(e->port) - 1); }
    return e;
}
const char *nw_endpoint_get_hostname(void *ep) { return ep ? ((DWEndpoint*)ep)->host : NULL; }
const char *nw_endpoint_get_port(void *ep) { return ep ? ((DWEndpoint*)ep)->port : NULL; }
void nw_endpoint_destroy(void *ep) { free(ep); }
void nw_release(void *o) { (void)o; }
void *nw_retain(void *o) { return o; }

void *nw_parameters_create(void) { return calloc(1, sizeof(DWParameters)); }
void *nw_parameters_create_secure_tcp(void *cfg, void *cfg2) { (void)cfg; (void)cfg2; DWParameters *p = (DWParameters*)calloc(1, sizeof(DWParameters)); p->secure = 0; return p; }
void *nw_parameters_create_secure_udp(void *cfg, void *cfg2) { return nw_parameters_create_secure_tcp(cfg, cfg2); }
void nw_parameters_set_reuse_local_address(void *p, int v) { (void)p; (void)v; }
void nw_parameters_set_required_interface_type(void *p, int t) { (void)p; (void)t; }
void nw_parameters_destroy(void *p) { free(p); }

void *nw_connection_create(void *endpoint, void *parameters) {
    (void)parameters;
    DWConn *c = (DWConn*)calloc(1, sizeof(DWConn));
    c->fd = -1;
    c->state = 3;
    DWEndpoint *e = (DWEndpoint*)endpoint;
    if (!e) return c;
    struct addrinfo hints, *res = NULL;
    memset(&hints, 0, sizeof(hints));
    hints.ai_family = AF_UNSPEC;
    hints.ai_socktype = SOCK_STREAM;
    if (getaddrinfo(e->host, e->port, &hints, &res) != 0 || !res) { c->state = 4; return c; }
    int fd = socket(res->ai_family, res->ai_socktype, res->ai_protocol);
    if (fd >= 0) {
        if (connect(fd, res->ai_addr, res->ai_addrlen) == 0) { c->fd = fd; c->state = 1; }
        else { close(fd); c->state = 4; }
    } else { c->state = 4; }
    freeaddrinfo(res);
    return c;
}
void nw_connection_set_queue(void *conn, void *queue) { if (conn) ((DWConn*)conn)->queue = queue; }
void nw_connection_set_state_changed_handler(void *conn, void *handler) {
    if (conn) ((DWConn*)conn)->state_handler = handler;
}
void nw_connection_start(void *conn) {
    DWConn *c = (DWConn*)conn;
    if (!c) return;
    c->started = 1;
    if (c->state_handler) {
        void (*h)(void*, int, void*) = (void (*)(void*, int, void*))block_invoke(c->state_handler);
        if (h) h(c->state_handler, c->state, NULL);
    }
}
int nw_connection_get_state(void *conn) { return conn ? ((DWConn*)conn)->state : 4; }
void nw_connection_cancel(void *conn) {
    DWConn *c = (DWConn*)conn;
    if (!c) return;
    if (c->fd >= 0) { close(c->fd); c->fd = -1; }
    c->state = 5;
    if (c->state_handler) {
        void (*h)(void*, int, void*) = (void (*)(void*, int, void*))block_invoke(c->state_handler);
        if (h) h(c->state_handler, 5, NULL);
    }
}
void nw_connection_force_cancel(void *conn) { nw_connection_cancel(conn); }
void nw_connection_cancel_current_endpoint(void *conn) { (void)conn; }

void nw_connection_send(void *conn, void *content, void *context, int is_complete, void *completion) {
    (void)context;
    DWConn *c = (DWConn*)conn;
    int ok = 0;
    if (c && c->fd >= 0) {
        DWData *d = (DWData*)content;
        size_t off = 0;
        ok = 1;
        while (d && off < d->len) {
            ssize_t n = write(c->fd, d->buf + off, d->len - off);
            if (n <= 0) { ok = 0; break; }
            off += (size_t)n;
        }
        if (is_complete) shutdown(c->fd, SHUT_WR);
    }
    if (completion) {
        void (*cb)(void*, void*) = (void (*)(void*, void*))block_invoke(completion);
        if (cb) cb(completion, ok ? NULL : (void*)1);
    }
}
void nw_connection_send_idempotent_content(void *conn, void *context, void *completion) {
    nw_connection_send(conn, dispatch_data_create_empty(), context, 1, completion);
}
void nw_connection_receive(void *conn, uint32_t min, uint32_t max, void *completion) {
    (void)min;
    DWConn *c = (DWConn*)conn;
    uint8_t *buf = (uint8_t*)malloc(max > 0 ? max : 4096);
    ssize_t n = -1;
    if (c && c->fd >= 0) {
        // The client half-closes the write side after sending its request, so
        // read until the server closes (EOF) to gather the full response.
        size_t total = 0, cap = max > 0 ? max : 65536;
        while (total < cap) {
            ssize_t r = read(c->fd, buf + total, cap - total);
            if (r <= 0) break;
            total += (size_t)r;
        }
        n = (ssize_t)total;
    }
    void *data = NULL;
    int complete = 0;
    if (n > 0) data = dispatch_data_create(buf, (size_t)n, NULL, NULL);
    else complete = 1;
    free(buf);
    if (completion) {
        void (*cb)(void*, void*, void*, int, void*) = (void (*)(void*, void*, void*, int, void*))block_invoke(completion);
        if (cb) cb(completion, data, NULL, complete, NULL);
    }
}
void nw_connection_receive_message(void *conn, void *completion) {
    nw_connection_receive(conn, 0, 65536, completion);
}
void nw_connection_batch(void *conn, void *block) {
    (void)conn;
    if (block) { void (*b)(void*) = (void (*)(void*))block_invoke(block); if (b) b(block); }
}
int nw_connection_copy_connected_port(void *conn) { (void)conn; return 0; }
void *nw_connection_copy_endpoint(void *conn) { (void)conn; return NULL; }
void nw_connection_set_read_close_handler(void *conn, void *h) { (void)conn; (void)h; }
void nw_connection_set_write_close_handler(void *conn, void *h) { (void)conn; (void)h; }

// ---- NWListener (minimal) ----
typedef struct DWListener { int fd; uint16_t port; void *handler; int state; } DWListener;
void *nw_listener_create(void *params) { (void)params; DWListener *l = (DWListener*)calloc(1, sizeof(DWListener)); l->fd = -1; l->state = 1; return l; }
void nw_listener_set_queue(void *l, void *q) { (void)l; (void)q; }
void nw_listener_set_new_connection_handler(void *l, void *h) { if (l) ((DWListener*)l)->handler = h; }
void nw_listener_set_state_changed_handler(void *l, void *h) { (void)l; (void)h; }
uint16_t nw_listener_get_port(void *l) { return l ? ((DWListener*)l)->port : 0; }
void nw_listener_start(void *l) { (void)l; }
void nw_listener_cancel(void *l) { (void)l; }
void nw_listener_set_new_connection_limit(void *l, uint32_t n) { (void)l; (void)n; }

// ---- nw_error_t ----
int nw_error_get_error_domain(void *e) { return e ? 1 : 0; }
int nw_error_get_error_code(void *e) { return e ? (int)(intptr_t)e : 0; }
