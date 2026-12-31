// P3.6 WebKit gate: WKWebView navigation history + WKNavigationDelegate
// lifecycle, WKBackForwardList, WKUserScript injection (documentStart/End),
// script message handlers (window.webkit.messageHandlers), findString and
// navigation policy cancellation.
#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#include <stdio.h>

@interface NSString (WKProbe)
- (const char *)UTF8String;
@end

@interface NavDel : NSObject <WKNavigationDelegate>
@property (nonatomic) int startCount;
@property (nonatomic) int commitCount;
@property (nonatomic) int finishCount;
@property (nonatomic) int cancelNext;
@property (nonatomic) int lastPolicy;
@end
@implementation NavDel
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(WKNavigation *)navigation { self.startCount++; }
- (void)webView:(WKWebView *)webView didCommitNavigation:(WKNavigation *)navigation { self.commitCount++; }
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation { self.finishCount++; }
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)action decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    self.lastPolicy = self.cancelNext ? 0 : 1;
    decisionHandler(self.cancelNext ? WKNavigationActionPolicyCancel : WKNavigationActionPolicyAllow);
}
@end

@interface MsgHandler : NSObject <WKScriptMessageHandler>
@property (nonatomic, copy) NSString *lastName;
@property (nonatomic, copy) NSString *lastBody;
@property (nonatomic) int count;
@end
@implementation MsgHandler
- (void)userContentController:(WKUserContentController *)uc didReceiveScriptMessage:(WKScriptMessage *)message {
    self.count++;
    self.lastName = message.name;
    self.lastBody = (NSString *)message.body;
}
@end

static NSString *evalJS(WKWebView *wv, NSString *js) {
    __block NSString *out = nil;
    [wv evaluateJavaScript:js completionHandler:^(id r, NSError *e) { out = (NSString *)r; }];
    return out;
}
static const char *cstr(NSString *s) { return s ? [s UTF8String] : "(null)"; }

int main(void) {
    @autoreleasepool {
        WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
        WKUserContentController *ucc = cfg.userContentController;
        WKUserScript *usStart = [[WKUserScript alloc] initWithSource:@"var __us = 'start';" injectionTime:WKUserScriptInjectionTimeAtDocumentStart forMainFrameOnly:YES];
        WKUserScript *usEnd = [[WKUserScript alloc] initWithSource:@"var __us2 = 'end';" injectionTime:WKUserScriptInjectionTimeAtDocumentEnd forMainFrameOnly:YES];
        [ucc addUserScript:usStart];
        [ucc addUserScript:usEnd];
        printf("userscript=count=%d src=%d time=%ld/%ld\n", (int)[[ucc userScripts] count], [[[ucc userScripts] objectAtIndexedSubscript:0] source] != nil,
               (long)[usStart injectionTime], (long)[usEnd injectionTime]);

        MsgHandler *mh = [[MsgHandler alloc] init];
        [ucc addScriptMessageHandler:mh name:@"native"];
        printf("msghandler=added=%d\n", mh != nil ? 1 : 0);

        WKWebView *wv = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, 320, 240) configuration:cfg];
        NavDel *del = [[NavDel alloc] init];
        wv.navigationDelegate = del;

        NSURL *u1 = [NSURL URLWithString:@"https://example.com/a"];
        NSURL *u2 = [NSURL URLWithString:@"https://example.com/b"];
        [wv loadHTMLString:@"<html><head><title>Page A</title></head><body>alpha hello</body></html>" baseURL:u1];
        [wv loadHTMLString:@"<html><head><title>Page B</title></head><body>beta world</body></html>" baseURL:u2];
        printf("nav=start=%d commit=%d finish=%d title=%s canBack=%d canFwd=%d\n", del.startCount, del.commitCount, del.finishCount,
               cstr(wv.title), wv.canGoBack ? 1 : 0, wv.canGoForward ? 1 : 0);

        WKBackForwardList *bfl = wv.backForwardList;
        printf("bfl=back=%d fwd=%d cur=%s backTitle=%s itemMinus1=%s\n",
               (int)[[bfl backList] count], (int)[[bfl forwardList] count],
               cstr(bfl.currentItem.title), cstr(bfl.backItem.title),
               cstr([bfl itemAtIndex:-1].title));

        [wv goBack];
        printf("back=title=%s url=%s canBack=%d canFwd=%d js=%s\n", cstr(wv.title), cstr([wv.URL absoluteString]),
               wv.canGoBack ? 1 : 0, wv.canGoForward ? 1 : 0,
               cstr(evalJS(wv, @"document.title + '|' + document.body.textContent")));
        [wv goForward];
        printf("fwd=title=%s url=%s canBack=%d canFwd=%d\n", cstr(wv.title), cstr([wv.URL absoluteString]),
               wv.canGoBack ? 1 : 0, wv.canGoForward ? 1 : 0);
        WKBackForwardListItem *first = [bfl itemAtIndex:-1];
        [wv goToBackForwardListItem:first];
        printf("goto=title=%s canFwd=%d\n", cstr(wv.title), wv.canGoForward ? 1 : 0);

        // user scripts: documentStart var + documentEnd var visible in evaluateJavaScript
        printf("userscript=js=%s\n", cstr(evalJS(wv, @"__us + ':' + __us2")));

        // postMessage -> native handler
        evalJS(wv, @"window.webkit.messageHandlers.native.postMessage('ping-42')");
        printf("message=count=%d name=%s body=%s\n", mh.count, cstr(mh.lastName), cstr(mh.lastBody));

        // findString
        __block int found = -1, notFound = -1;
        [wv findString:@"alpha" withConfiguration:[[WKFindConfiguration alloc] init] completionHandler:^(WKFindResult *r) { found = r.matchFound ? 1 : 0; }];
        [wv findString:@"zzz-not-there" withConfiguration:nil completionHandler:^(WKFindResult *r) { notFound = r.matchFound ? 1 : 0; }];
        printf("find=hit=%d miss=%d\n", found, notFound);

        // policy cancel
        del.cancelNext = 1;
        WKNavigation *n = [wv loadHTMLString:@"<html><title>Nope</title></html>" baseURL:u2];
        printf("cancel=nav=%d title=%s policy=%d\n", n == nil ? 1 : 0, cstr(wv.title), del.lastPolicy);
        del.cancelNext = 0;

        // content world / frame info
        WKContentWorld *world = [WKContentWorld pageWorld];
        printf("world=%d name=%d\n", world != nil ? 1 : 0, [WKContentWorld worldWithName:@"x"].name == nil ? 1 : 0);

        // ---- P3.6: snapshot + PDF (layout/rendering) ----
        [wv loadHTMLString:@"<html><head><title>Snap</title></head><body bgcolor=\"#336699\">body</body></html>" baseURL:u1];
        WKSnapshotConfiguration *sc = [[WKSnapshotConfiguration alloc] init];
        sc.rect = CGRectMake(0, 0, 64, 32);
        __block NSImage *snap = nil;
        [wv takeSnapshotWithConfiguration:sc completionHandler:^(NSImage *img, NSError *e) { snap = img; }];
        printf("snapshot=%d size=%.0fx%.0f ok=%d\n", snap != nil, snap ? snap.size.width : 0, snap ? snap.size.height : 0, snap && [snap size].width > 0 ? 1 : 0);
        WKPDFConfiguration *pc = [[WKPDFConfiguration alloc] init];
        pc.rect = CGRectMake(0, 0, 200, 100);
        __block NSData *pdf = nil;
        [wv createPDFWithConfiguration:pc completionHandler:^(NSData *d, NSError *e) { pdf = d; }];
        const char *pb = pdf ? (const char *)[pdf bytes] : NULL;
        printf("pdf=ok=%d len=%d magic=%d\n", pdf != nil, pdf ? (int)[pdf length] : 0, pb && [pdf length] >= 5 && memcmp(pb, "%PDF-", 5) == 0 ? 1 : 0);
        // ---- P3.6: CSS block layout rendering in snapshots ----
        {
            extern const unsigned char *_dwCGImageCopyPixels(void *img, int *w, int *h);
            extern void *_dwNSImageGetCGImage(void *img);
            WKWebView *cw = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, 100, 80) configuration:cfg];
            [cw loadHTMLString:@"<html><body bgcolor=\"#ffffff\"><div style=\"background-color:#ff0000;height:30px;width:100px\">Red</div><div style=\"background-color:#00ff00;height:20px;margin-top:5px;width:80px\">Green</div></body></html>" baseURL:u1];
            WKSnapshotConfiguration *cs = [[WKSnapshotConfiguration alloc] init];
            cs.rect = CGRectMake(0, 0, 100, 80);
            __block NSImage *csnap = nil;
            [cw takeSnapshotWithConfiguration:cs completionHandler:^(NSImage *img, NSError *e) { csnap = img; }];
            void *ccg = csnap ? _dwNSImageGetCGImage((__bridge void *)csnap) : NULL;
            const unsigned char *cp = ccg ? _dwCGImageCopyPixels(ccg, NULL, NULL) : NULL;
            if (cp) {
                int i10 = (10 * 100 + 50) * 4, i40 = (40 * 100 + 50) * 4, i70 = (70 * 100 + 50) * 4;
                printf("csslayout=red=%d,%d,%d green=%d,%d,%d white=%d,%d,%d\n",
                       cp[i10], cp[i10+1], cp[i10+2], cp[i40], cp[i40+1], cp[i40+2], cp[i70], cp[i70+1], cp[i70+2]);
            } else {
                printf("csslayout=nil\n");
            }
        }
        printf("WEBKIT_PROBE_DONE\n");
    }
    return 0;
}
