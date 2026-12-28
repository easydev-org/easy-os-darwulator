#include <stdio.h>
#include <string.h>
#include <CFNetwork/CFNetwork.h>
#include <CoreFoundation/CoreFoundation.h>

int main(void) {
    CFStringRef url = CFStringCreateWithCString(NULL, "http://example.invalid/", kCFStringEncodingUTF8);
    CFStringRef method = CFStringCreateWithCString(NULL, "GET", kCFStringEncodingUTF8);
    CFHTTPMessageRef req = CFHTTPMessageCreateRequest(NULL, method, url, kCFHTTPVersion1_1);
    CFHTTPMessageSetHeaderFieldValue(req, CFSTR("User-Agent"), CFSTR("darwulator-test"));
    CFHTTPMessageSetBody(req, CFSTR(""));
    printf("req=%d complete=%d\n", req != NULL, CFHTTPMessageIsHeaderComplete(req));
    CFHTTPMessageRef resp = CFHTTPMessageCreateResponse(NULL, 200, CFSTR("OK"), kCFHTTPVersion1_1);
    printf("resp=%d status=%ld\n", resp != NULL, (long)CFHTTPMessageGetResponseStatusCode(resp));
    return 0;
}
