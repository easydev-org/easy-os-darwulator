// WKWebView real network load: loadRequest over HTTP through the
// NSURLSession worker thread, then read title/html via evaluateJavaScript.
#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#include <stdio.h>
int main(void) {
    @autoreleasepool {
        const char *u = getenv("DW_TEST_WEB_URL");
        if (!u) u = "http://127.0.0.1:18080/page.html";
        WKWebView *wv = [[WKWebView alloc] initWithFrame:NSMakeRect(0, 0, 400, 300) configuration:[[WKWebViewConfiguration alloc] init]];
        [wv loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:[NSString stringWithUTF8String:u]]]];
        printf("net title=%s loading=%d\n", wv.title ? [wv.title UTF8String] : "(null)", wv.loading ? 1 : 0);
        __block NSString *out = nil;
        [wv evaluateJavaScript:@"document.title + ':' + document.body.innerHTML.length" completionHandler:^(id r, NSError *e) { out = (NSString *)r; }];
        printf("net js=%s\n", out ? [out UTF8String] : "(null)");
    }
    return 0;
}
