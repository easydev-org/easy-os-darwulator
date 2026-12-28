#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <Network/Network.h>
#include <CoreVideo/CoreVideo.h>
#include <IOSurface/IOSurface.h>
#include <CoreFoundation/CoreFoundation.h>

int main(void) {
    // ---- Network: real TCP connection to the local HTTP server ----
    const char *host = getenv("DW_TEST_HOST") ? getenv("DW_TEST_HOST") : "127.0.0.1";
    const char *port = getenv("DW_TEST_PORT") ? getenv("DW_TEST_PORT") : "18080";
    nw_endpoint_t ep = nw_endpoint_create_host(host, port);
    nw_parameters_t params = nw_parameters_create_secure_tcp(NW_PARAMETERS_DISABLE_PROTOCOL, NW_PARAMETERS_DISABLE_PROTOCOL);
    nw_connection_t conn = nw_connection_create(ep, params);
    static int state = -1;
    nw_connection_set_queue(conn, dispatch_get_main_queue());
    nw_connection_set_state_changed_handler(conn, ^(nw_connection_state_t s, nw_error_t err) { state = (int)s; });
    nw_connection_start(conn);
    printf("nw endpoint=%d conn=%d state=%d\n", ep != NULL, conn != NULL, state);

    const char *req = "GET /pixel.png HTTP/1.0\r\nHost: 127.0.0.1\r\nConnection: close\r\n\r\n";
    dispatch_data_t reqData = dispatch_data_create(req, strlen(req), NULL, NULL);
    static int sent = -1;
    nw_connection_send(conn, reqData, NW_CONNECTION_DEFAULT_MESSAGE_CONTEXT, true, ^(nw_error_t err) { sent = err == NULL ? 0 : 1; });
    printf("nw send=%d\n", sent);

    static unsigned char *body = NULL;
    static size_t bodyLen = 0;
    static int done = 0;
    nw_connection_receive(conn, 1, 65536, ^(dispatch_data_t content, nw_content_context_t ctx, bool is_complete, nw_error_t err) {
        if (content) {
            dispatch_data_t flat = dispatch_data_create_concat(content, dispatch_data_create(NULL, 0, NULL, NULL));
            const void *buf = NULL;
            size_t sz = 0;
            dispatch_data_t mapped = dispatch_data_create_map(flat, &buf, &sz);
            if (buf && sz > 0) {
                const unsigned char *ub = (const unsigned char *)buf;
                const unsigned char *bodyPtr = ub;
                size_t bl = sz;
                for (size_t i = 0; i + 3 < sz; i++) {
                    if (ub[i] == 13 && ub[i+1] == 10 && ub[i+2] == 13 && ub[i+3] == 10) { bodyPtr = ub + i + 4; bl = sz - (i + 4); break; }
                }
                body = (unsigned char *)malloc(bl);
                memcpy(body, bodyPtr, bl);
                bodyLen = bl;
            }
            (void)mapped;
        }
        done = 1;
    });
    int hasPng = 0;
    if (body && bodyLen > 8 && memcmp(body, "\x89PNG", 4) == 0) hasPng = 1;
    printf("nw recv done=%d bytes=%zu png=%d\n", done, bodyLen, hasPng);
    nw_connection_cancel(conn);

    // ---- CoreVideo: real malloc-backed pixel buffer ----
    CVPixelBufferRef pb = NULL;
    CVReturn cr = CVPixelBufferCreate(NULL, 4, 3, kCVPixelFormatType_32BGRA, NULL, &pb);
    int locked = CVPixelBufferLockBaseAddress(pb, 0);
    unsigned char *base = (unsigned char *)CVPixelBufferGetBaseAddress(pb);
    size_t bpr = CVPixelBufferGetBytesPerRow(pb);
    if (base) {
        for (int y = 0; y < 3; y++) for (int x = 0; x < 4; x++) {
            unsigned char *p = base + y * bpr + x * 4;
            p[0] = (unsigned char)(x * 10); p[1] = (unsigned char)(y * 20); p[2] = 7; p[3] = 255;
        }
    }
    unsigned char check = base ? base[1 * bpr + 2 * 4 + 1] : 0;
    int unlocked = CVPixelBufferUnlockBaseAddress(pb, 0);
    printf("cv create=%d w=%zu h=%zu bpr=%zu lock=%d unlock=%d px=%d\n",
           (int)cr, CVPixelBufferGetWidth(pb), CVPixelBufferGetHeight(pb),
           CVPixelBufferGetBytesPerRow(pb), locked, unlocked, (int)check);
    CVPixelBufferRelease(pb);

    // ---- IOSurface: properties, lock/unlock, ID ----
    CFMutableDictionaryRef props = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    int w = 8, h = 6;
    CFNumberRef nw = CFNumberCreate(NULL, kCFNumberIntType, &w);
    CFNumberRef nh = CFNumberCreate(NULL, kCFNumberIntType, &h);
    CFDictionarySetValue(props, kIOSurfaceWidth, nw);
    CFDictionarySetValue(props, kIOSurfaceHeight, nh);
    IOSurfaceRef surf = IOSurfaceCreate(props);
    uint32_t seed = 0;
    IOSurfaceLock(surf, 0, &seed);
    unsigned char *sb = (unsigned char *)IOSurfaceGetBaseAddress(surf);
    if (sb) { sb[0] = 0xAB; sb[1] = 0xCD; }
    IOSurfaceUnlock(surf, 0, NULL);
    printf("io surf=%d %zux%zu bpr=%zu id=%u lock=%d unlock=%d data=%02x%02x\n",
           surf != NULL, IOSurfaceGetWidth(surf), IOSurfaceGetHeight(surf),
           IOSurfaceGetBytesPerRow(surf), IOSurfaceGetID(surf),
           (int)IOSurfaceLock(surf, 0, NULL), (int)IOSurfaceUnlock(surf, 0, NULL),
           sb ? sb[0] : 0, sb ? sb[1] : 0);
    free(body);
    return 0;
}
