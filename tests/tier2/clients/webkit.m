#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#include <stdio.h>
int main(void) {
    @autoreleasepool {
        WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
        WKWebsiteDataStore *ds = [WKWebsiteDataStore nonPersistentDataStore];
        cfg.websiteDataStore = ds;
        WKWebView *wv = [[WKWebView alloc] initWithFrame:NSMakeRect(0, 0, 800, 600) configuration:cfg];
        [wv loadHTMLString:@"<html><head><title>Hello WebKit</title></head><body>hi</body></html>" baseURL:nil];
        printf("webview=%d title=%s loading=%d progress=%.0f persistent=%d\n", wv != nil, wv.title ? [wv.title UTF8String] : "(null)", wv.loading ? 1 : 0, wv.estimatedProgress, ds.isPersistent ? 1 : 0);
        // Real JavaScript execution through the vendored Duktape engine, with
        // the page's title/html exposed as a minimal DOM.
        __block NSString *jsOut = nil;
        [wv evaluateJavaScript:@"document.title + ':' + (6*7)" completionHandler:^(id r, NSError *e) { jsOut = (NSString *)r; }];
        printf("js=%s\n", jsOut ? [jsOut UTF8String] : "(null)");
        __block NSString *jsErr = nil;
        [wv evaluateJavaScript:@"var a=[1,2,3]; a.map(function(x){return x*x}).join(',') + ':' + document.body.innerHTML.length" completionHandler:^(id r, NSError *e) { jsErr = (NSString *)r; }];
        printf("js2=%s\n", jsErr ? [jsErr UTF8String] : "(null)");
    }
    return 0;
}
