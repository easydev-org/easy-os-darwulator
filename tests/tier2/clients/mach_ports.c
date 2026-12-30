// Mach port IPC: mach_msg send/recv round trip, reply ports, timeouts,
// bootstrap check_in/look_up, port right allocation.
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#include <mach/mach.h>
#include <mach/message.h>
#include <mach/port.h>
#include <bootstrap.h>
extern mach_port_t mach_reply_port(void);

typedef struct {
    mach_msg_header_t hdr;
    uint32_t body[4];
} msg_t;

static mach_port_t mk_recv_port(void) {
    mach_port_t p = MACH_PORT_NULL;
    kern_return_t kr = mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &p);
    return kr == KERN_SUCCESS ? p : MACH_PORT_NULL;
}

int main(void) {
    // 1) Basic send/receive on an allocated receive right.
    mach_port_t svc = mk_recv_port();
    printf("alloc=%d\n", svc != 0);

    msg_t m;
    memset(&m, 0, sizeof(m));
    m.hdr.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, MACH_MSG_TYPE_MAKE_SEND);
    m.hdr.msgh_size = sizeof(m);
    m.hdr.msgh_remote_port = svc;
    m.hdr.msgh_local_port = MACH_PORT_NULL;
    m.hdr.msgh_id = 0x1234;
    m.body[0] = 42;
    m.body[1] = 0xfeedface;
    kern_return_t kr = mach_msg(&m.hdr, MACH_SEND_MSG, sizeof(m), 0, MACH_PORT_NULL, 0, 0);
    printf("send=%d\n", kr);

    msg_t r;
    memset(&r, 0, sizeof(r));
    kr = mach_msg(&r.hdr, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof(r), svc, 200, 0);
    printf("recv=%d id=%d body0=%u body1=%x\n", kr, (int)r.hdr.msgh_id, r.body[0], r.body[1]);

    // 2) Receive timeout when no message is queued.
    kr = mach_msg(&r.hdr, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof(r), svc, 50, 0);
    printf("timeout=%#x\n", (unsigned)kr);

    // 3) MACH_RCV_LARGE reports the required size.
    msg_t big;
    memset(&big, 0, sizeof(big));
    big.hdr.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, MACH_MSG_TYPE_MAKE_SEND);
    big.hdr.msgh_size = sizeof(big);
    big.hdr.msgh_remote_port = svc;
    big.hdr.msgh_id = 7;
    mach_msg(&big.hdr, MACH_SEND_MSG, sizeof(big), 0, MACH_PORT_NULL, 0, 0);
    msg_t small;
    memset(&small, 0, sizeof(small));
    kr = mach_msg(&small.hdr, MACH_RCV_MSG | MACH_RCV_TIMEOUT | MACH_RCV_LARGE, 0, sizeof(mach_msg_header_t), svc, 100, 0);
    printf("toolarge=%#x need=%u\n", (unsigned)kr, small.hdr.msgh_size);

    // 4) Bootstrap: register a service, look it up, send to the looked-up port.
    mach_port_t port2 = MACH_PORT_NULL;
    kr = bootstrap_check_in(bootstrap_port, "com.darwulator.test.svc", &port2);
    printf("checkin=%d\n", kr);
    mach_port_t looked = MACH_PORT_NULL;
    kr = bootstrap_look_up(bootstrap_port, "com.darwulator.test.svc", &looked);
    printf("lookup=%d found=%d\n", kr, looked != 0);
    kr = bootstrap_look_up(bootstrap_port, "com.darwulator.missing", &looked);
    printf("missing=%d\n", kr);

    msg_t m2;
    memset(&m2, 0, sizeof(m2));
    m2.hdr.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, MACH_MSG_TYPE_MAKE_SEND);
    m2.hdr.msgh_size = sizeof(m2);
    m2.hdr.msgh_remote_port = looked;
    m2.hdr.msgh_id = 99;
    m2.body[0] = 123;
    kr = mach_msg(&m2.hdr, MACH_SEND_MSG, sizeof(m2), 0, MACH_PORT_NULL, 0, 0);
    msg_t r2;
    memset(&r2, 0, sizeof(r2));
    kern_return_t kr2 = mach_msg(&r2.hdr, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof(r2), port2, 100, 0);
    printf("bootstrap_send=%d recv=%d body0=%u\n", kr, kr2, r2.body[0]);

    // 5) Reply port: send MAVS with a reply port, receive reply on it.
    mach_port_t rp = mach_reply_port();
    msg_t m3;
    memset(&m3, 0, sizeof(m3));
    m3.hdr.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_MAKE_SEND, MACH_MSG_TYPE_MAKE_SEND_ONCE);
    m3.hdr.msgh_size = sizeof(m3);
    m3.hdr.msgh_remote_port = svc;
    m3.hdr.msgh_local_port = rp;
    m3.hdr.msgh_id = 5;
    mach_msg(&m3.hdr, MACH_SEND_MSG, sizeof(m3), 0, MACH_PORT_NULL, 0, 0);
    msg_t r3;
    memset(&r3, 0, sizeof(r3));
    kr = mach_msg(&r3.hdr, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof(r3), svc, 100, 0);
    printf("reply_in=%d reply_port=%d\n", kr, r3.hdr.msgh_remote_port == rp);
    // Send the reply back to the reply port.
    r3.hdr.msgh_bits = MACH_MSGH_BITS(MACH_MSG_TYPE_COPY_SEND, 0);
    r3.hdr.msgh_remote_port = r3.hdr.msgh_remote_port;
    r3.body[0] = 777;
    kr = mach_msg(&r3.hdr, MACH_SEND_MSG, sizeof(r3), 0, MACH_PORT_NULL, 0, 0);
    msg_t r4;
    memset(&r4, 0, sizeof(r4));
    kr2 = mach_msg(&r4.hdr, MACH_RCV_MSG | MACH_RCV_TIMEOUT, 0, sizeof(r4), rp, 100, 0);
    printf("reply=%d recv=%d body0=%u\n", kr, kr2, r4.body[0]);
    return 0;
}
