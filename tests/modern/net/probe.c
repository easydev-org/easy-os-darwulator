// P3.1 networking gate: CFNetwork CFHTTPMessage (request line, headers,
// body, response status + headers + body) — the C surface real apps use for
// HTTP framing; URL loading via URLSession is covered in tier2 (network_media).
#include <stdio.h>
#include <string.h>
#include <CFNetwork/CFNetwork.h>
#include <CoreFoundation/CoreFoundation.h>

int main(void) {
    CFStringRef url = CFStringCreateWithCString(NULL, "http://example.invalid/health?q=1", kCFStringEncodingUTF8);
    CFStringRef method = CFStringCreateWithCString(NULL, "POST", kCFStringEncodingUTF8);
    CFHTTPMessageRef req = CFHTTPMessageCreateRequest(NULL, method, url, kCFHTTPVersion1_1);
    CFStringRef kUA = CFStringCreateWithCString(NULL, "User-Agent", kCFStringEncodingUTF8);
    CFStringRef kCT = CFStringCreateWithCString(NULL, "Content-Type", kCFStringEncodingUTF8);
    CFStringRef vUA = CFStringCreateWithCString(NULL, "modern-net", kCFStringEncodingUTF8);
    CFStringRef vCT = CFStringCreateWithCString(NULL, "application/json", kCFStringEncodingUTF8);
    CFHTTPMessageSetHeaderFieldValue(req, kUA, vUA);
    CFHTTPMessageSetHeaderFieldValue(req, kCT, vCT);
    const char *body = "{\"k\":1}";
    CFHTTPMessageSetBody(req, CFDataCreate(NULL, (const UInt8 *)body, (CFIndex)strlen(body)));
    // Header/body getters take CFString/CFDataRefs (CFSTR() literals are not
    // CF objects here, so pass CFStringCreateWithCString values).
    CFStringRef ua = CFHTTPMessageCopyHeaderFieldValue(req, kUA);
    char uab[64] = {0};
    if (ua) CFStringGetCString(ua, uab, sizeof uab, kCFStringEncodingUTF8);
    const char *reqBody = (const char *)CFHTTPMessageCopyBody(req);
    printf("req=valid=%d complete=%d ua=%s body=%s\n", req != NULL, CFHTTPMessageIsHeaderComplete(req), uab, reqBody ? reqBody : "");

    CFHTTPMessageRef resp = CFHTTPMessageCreateResponse(NULL, 200, CFSTR("OK"), kCFHTTPVersion1_1);
    CFHTTPMessageSetHeaderFieldValue(resp, CFStringCreateWithCString(NULL, "Content-Length", kCFStringEncodingUTF8), CFStringCreateWithCString(NULL, "5", kCFStringEncodingUTF8));
    CFHTTPMessageSetHeaderFieldValue(resp, kCT, CFStringCreateWithCString(NULL, "text/plain", kCFStringEncodingUTF8));
    const char *payload = "hello";
    CFHTTPMessageAppendBytes(resp, (const UInt8 *)payload, 5);
    const char *got = (const char *)CFHTTPMessageCopyBody(resp);
    CFStringRef ct = CFHTTPMessageCopyHeaderFieldValue(resp, kCT);
    char ctb[64] = {0};
    if (ct) CFStringGetCString(ct, ctb, sizeof ctb, kCFStringEncodingUTF8);
    printf("resp=status=%ld body=%s ct=%s\n", (long)CFHTTPMessageGetResponseStatusCode(resp), got, ctb);

    // error response framing
    CFHTTPMessageRef err = CFHTTPMessageCreateResponse(NULL, 404, CFSTR("Not Found"), kCFHTTPVersion1_1);
    printf("err=status=%ld\n", (long)CFHTTPMessageGetResponseStatusCode(err));
    printf("NET_PROBE_DONE\n");
    return 0;
}
