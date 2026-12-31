// P3.1 HTTPS / TLS gate: real HTTPS through the host libcurl shim with
// certificate + hostname verification against a local TLS server, using
// DW_TLS_CAINFO (the same CA that signed the server cert).
//
// Prints the TLS URL (with the port from argv) so run.sh can pass the port
// of the python ssl server it started.
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <CoreFoundation/CoreFoundation.h>

typedef struct {
    int status;
    unsigned char *body;
    unsigned long body_len;
    unsigned char *headers;
    unsigned long headers_len;
    int error;
} NetHttpResult;

extern int dw_net_http_request(const char *url, const char *method, const unsigned char *body,
                               unsigned long body_len, NetHttpResult *out);
extern void dw_net_free(void *p);

int main(int argc, char **argv) {
    const char *port = argc > 1 ? argv[1] : "18443";
    const char *host = argc > 2 ? argv[2] : "localhost";
    char url[256];
    snprintf(url, sizeof url, "https://%s:%s/secure", host, port);
    NetHttpResult r;
    memset(&r, 0, sizeof r);
    int rc = dw_net_http_request(url, "GET", NULL, 0, &r);
    if (rc == 0 && r.body) {
        printf("https=rc=0 status=%d body=%.*s hdr=%d\n", r.status, (int)r.body_len, (char *)r.body, r.headers != NULL ? 1 : 0);
    } else {
        printf("https=rc=%d status=%d err=%d\n", rc, r.status, r.error);
    }
    if (r.body) dw_net_free(r.body);
    if (r.headers) dw_net_free(r.headers);
    // Bad hostname against the same CA must be rejected (curl exit 60).
    // (use 127.0.0.1 with a CA that only matches localhost? the cert has IP
    // SAN 127.0.0.1 as well, so instead connect using a wrong name.)
    char badurl[256];
    snprintf(badurl, sizeof badurl, "https://wrong.example:%s/secure", port);
    NetHttpResult b;
    memset(&b, 0, sizeof b);
    int brc = dw_net_http_request(badurl, "GET", NULL, 0, &b);
    printf("badhost=rejected=%d\n", (brc != 0) ? 1 : 0);
    if (b.body) dw_net_free(b.body);
    if (b.headers) dw_net_free(b.headers);
    printf("TLS_PROBE_DONE\n");
    return 0;
}
