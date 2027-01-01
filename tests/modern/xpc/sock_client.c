// P3.1 XPC over a real Unix socket (client side): call the service with a
// framed request and read the framed reply.
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
extern int dw_xpc_call(const char *name, const void *req, int reqlen, void *buf, int cap);
int main(void) {
    const char *name = getenv("DW_XPC_NAME");
    if (!name) name = "modern.xpc.sock";
    char buf[512]; memset(buf, 0, sizeof buf);
    const char *req = "hello-xpc";
    int n = dw_xpc_call(name, req, (int)strlen(req), buf, (int)sizeof(buf) - 1);
    printf("client=call=%d reply=%s\n", n, buf);
    printf("SOCK_CLIENT_DONE\n");
    return 0;
}
