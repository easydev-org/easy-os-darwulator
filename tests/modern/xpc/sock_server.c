// P3.1 XPC over a real Unix socket (server side): listen on the service
// socket, accept one client, read its framed message, echo "pong:<msg>" back.
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
extern int dw_xpc_listen(const char *name);
extern int dw_xpc_accept(int fd);
extern int dw_xpc_recv(int fd, void *buf, int cap);
extern int dw_xpc_send_fd(int fd, const void *data, int len);
extern void dw_xpc_close(int fd);
int main(void) {
    const char *name = getenv("DW_XPC_NAME");
    if (!name) name = "modern.xpc.sock";
    int lfd = dw_xpc_listen(name);
    printf("server=listen=%d\n", lfd >= 0 ? 1 : 0);
    fflush(stdout);
    if (lfd < 0) return 1;
    int cfd = dw_xpc_accept(lfd);
    printf("server=accept=%d\n", cfd >= 0 ? 1 : 0);
    fflush(stdout);
    if (cfd < 0) return 1;
    char buf[512]; memset(buf, 0, sizeof buf);
    int n = dw_xpc_recv(cfd, buf, (int)sizeof(buf) - 1);
    printf("server=recv=%d msg=%s\n", n, buf);
    char reply[600];
    int rl = snprintf(reply, sizeof reply, "pong:%s", buf);
    int sent = dw_xpc_send_fd(cfd, reply, rl);
    printf("server=sent=%d\n", sent);
    fflush(stdout);
    dw_xpc_close(cfd);
    dw_xpc_close(lfd);
    return 0;
}
