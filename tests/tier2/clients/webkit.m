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
    }
    return 0;
}
