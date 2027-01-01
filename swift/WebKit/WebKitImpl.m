#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <WebKit/WebKit.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "duktape.h"
#import <objc/runtime.h>
#import <objc/message.h>

// State side tables in plain C (avoids depending on Foundation collections in
// the runtime's early init path).
#define MAXOBJ 256
typedef struct { id obj; BOOL persistent; } DSRec;
static DSRec gDS[MAXOBJ]; static int gDSN;
static DSRec *dsrec(id o) { for (int i = 0; i < gDSN; i++) if (gDS[i].obj == o) return &gDS[i]; if (gDSN < MAXOBJ) { gDS[gDSN].obj = o; gDS[gDSN].persistent = YES; return &gDS[gDSN++]; } return &gDS[0]; }

typedef struct { id obj; WKWebViewConfiguration *cfg; NSString *title; NSURL *url; BOOL loading; double progress; NSString *html;
    id navDelegate; id uiDelegate;
    id items[64]; int itemCount; int curIdx;
} WVRec;
static WVRec gWV[MAXOBJ]; static int gWVN;
static WVRec *wvrec(id o) { for (int i = 0; i < gWVN; i++) if (gWV[i].obj == o) return &gWV[i]; if (gWVN < MAXOBJ) { WVRec *r = &gWV[gWVN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->curIdx = -1; return r; } return &gWV[0]; }

// ---- WKBackForwardListItem / WKBackForwardList -----------------------------
typedef struct { id obj; NSURL *url; NSString *title; NSURL *initialURL; NSString *html; } BFItemRec;
static BFItemRec gBFI[128]; static int gBFIN;
static BFItemRec *bfirec(id o) { for (int i = 0; i < gBFIN; i++) if ((id)gBFI[i].obj == o) return &gBFI[i]; if (gBFIN < 128) { BFItemRec *r = &gBFI[gBFIN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gBFI[0]; }
@implementation WKBackForwardListItem
- (NSURL *)URL { return bfirec(self)->url; }
- (NSString *)title { return bfirec(self)->title; }
- (NSURL *)initialURL { return bfirec(self)->initialURL ?: bfirec(self)->url; }
@end

typedef struct { id obj; WKWebView *webView; } BFListRec;
static BFListRec gBFL[64]; static int gBFLN;
static BFListRec *bflrec(id o) { for (int i = 0; i < gBFLN; i++) if ((id)gBFL[i].obj == o) return &gBFL[i]; if (gBFLN < 64) { BFListRec *r = &gBFL[gBFLN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gBFL[0]; }
@implementation WKBackForwardList
- (WKBackForwardListItem *)currentItem { WVRec *r = wvrec(bflrec(self)->webView); return (r->curIdx >= 0 && r->curIdx < r->itemCount) ? r->items[r->curIdx] : nil; }
- (WKBackForwardListItem *)backItem { WVRec *r = wvrec(bflrec(self)->webView); return (r->curIdx > 0) ? r->items[r->curIdx - 1] : nil; }
- (WKBackForwardListItem *)forwardItem { WVRec *r = wvrec(bflrec(self)->webView); return (r->curIdx >= 0 && r->curIdx + 1 < r->itemCount) ? r->items[r->curIdx + 1] : nil; }
- (WKBackForwardListItem *)itemAtIndex:(NSInteger)index {
    WVRec *r = wvrec(bflrec(self)->webView);
    NSInteger i = r->curIdx + index;
    return (i >= 0 && i < r->itemCount) ? r->items[i] : nil;
}
- (NSArray<WKBackForwardListItem *> *)backList {
    WVRec *r = wvrec(bflrec(self)->webView);
    NSMutableArray *a = [NSMutableArray array];
    for (int i = 0; i < r->curIdx; i++) [a addObject:r->items[i]];
    return a;
}
- (NSArray<WKBackForwardListItem *> *)forwardList {
    WVRec *r = wvrec(bflrec(self)->webView);
    NSMutableArray *a = [NSMutableArray array];
    for (int i = r->curIdx + 1; i < r->itemCount; i++) [a addObject:r->items[i]];
    return a;
}
@end

// ---- WKUserScript / WKContentWorld / WKFrameInfo / WKNavigation / WKFind* --
typedef struct { id obj; NSString *source; NSInteger injectionTime; BOOL forMainFrameOnly; } USRec;
static USRec gUS[64]; static int gUSN;
static USRec *usrec(id o) { for (int i = 0; i < gUSN; i++) if ((id)gUS[i].obj == o) return &gUS[i]; if (gUSN < 64) { USRec *r = &gUS[gUSN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->forMainFrameOnly = YES; return r; } return &gUS[0]; }
@implementation WKUserScript
- (instancetype)initWithSource:(NSString *)source injectionTime:(WKUserScriptInjectionTime)injectionTime forMainFrameOnly:(BOOL)forMainFrameOnly {
    self = [super init];
    if (self) { USRec *r = usrec(self); r->source = [source copy]; r->injectionTime = (NSInteger)injectionTime; r->forMainFrameOnly = forMainFrameOnly; }
    return self;
}
- (instancetype)initWithSource:(NSString *)source injectionTime:(WKUserScriptInjectionTime)injectionTime forMainFrameOnly:(BOOL)forMainFrameOnly inContentWorld:(WKContentWorld *)contentWorld {
    return [self initWithSource:source injectionTime:injectionTime forMainFrameOnly:forMainFrameOnly];
}
- (NSString *)source { return usrec(self)->source; }
- (WKUserScriptInjectionTime)injectionTime { return (WKUserScriptInjectionTime)usrec(self)->injectionTime; }
- (BOOL)isForMainFrameOnly { return usrec(self)->forMainFrameOnly; }
@end

static WKContentWorld *gPageWorld = nil, *gDefaultClientWorld = nil;
@implementation WKContentWorld
+ (WKContentWorld *)pageWorld { if (!gPageWorld) { gPageWorld = [[self alloc] init]; } return gPageWorld; }
+ (WKContentWorld *)defaultClientWorld { if (!gDefaultClientWorld) { gDefaultClientWorld = [[self alloc] init]; } return gDefaultClientWorld; }
+ (WKContentWorld *)worldWithName:(NSString *)name { return [self pageWorld]; }
- (NSString *)name { return nil; }
@end

typedef struct { id obj; BOOL mainFrame; NSURLRequest *request; } FIRec;
static FIRec gFI[64]; static int gFIN;
static FIRec *firec(id o) { for (int i = 0; i < gFIN; i++) if ((id)gFI[i].obj == o) return &gFI[i]; if (gFIN < 64) { FIRec *r = &gFI[gFIN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->mainFrame = YES; return r; } return &gFI[0]; }
@implementation WKFrameInfo
- (BOOL)isMainFrame { return firec(self)->mainFrame; }
- (NSURLRequest *)request { return firec(self)->request; }
- (WKWebView *)webView { return nil; }
@end

typedef struct { id obj; WKWebView *webView; } WVNavRec;
static WVNavRec gWVNav[64]; static int gWVNavN;
static WVNavRec *wvnavrec(id o) { for (int i = 0; i < gWVNavN; i++) if ((id)gWVNav[i].obj == o) return &gWVNav[i]; if (gWVNavN < 64) { WVNavRec *r = &gWVNav[gWVNavN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gWVNav[0]; }
@implementation WKNavigation
- (WKWebView *)webView { return wvnavrec(self)->webView; }
@end

@implementation WKFindConfiguration
- (instancetype)init { self = [super init]; if (self) { _backwards = NO; _caseSensitive = NO; _wraps = YES; } return self; }
@end
@implementation WKFindResult
- (instancetype)init { self = [super init]; if (self) { _matchFound = NO; } return self; }
- (instancetype)initWithMatch:(BOOL)m { self = [super init]; if (self) { _matchFound = m; } return self; }
@end

typedef struct { id obj; id body; WKWebView *webView; NSString *name; } SMsgRec;
static SMsgRec gSM[64]; static int gSMN;
static SMsgRec *smrec(id o) { for (int i = 0; i < gSMN; i++) if ((id)gSM[i].obj == o) return &gSM[i]; if (gSMN < 64) { SMsgRec *r = &gSM[gSMN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gSM[0]; }
@implementation WKScriptMessage
- (id)body { return smrec(self)->body; }
- (WKWebView *)webView { return smrec(self)->webView; }
- (NSString *)name { return smrec(self)->name; }
- (WKContentWorld *)world { return [WKContentWorld pageWorld]; }
@end

@implementation WKScriptMessageHandlerShim
- (void)userContentController:(WKUserContentController *)uc didReceiveScriptMessage:(WKScriptMessage *)m {}
@end

typedef struct { id obj; NSURLRequest *request; NSInteger navType; WKFrameInfo *sourceFrame; } NARec;
static NARec gNA[64]; static int gNAN;
static NARec *narec(id o) { for (int i = 0; i < gNAN; i++) if ((id)gNA[i].obj == o) return &gNA[i]; if (gNAN < 64) { NARec *r = &gNA[gNAN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->navType = 0; return r; } return &gNA[0]; }
@implementation WKNavigationAction
- (NSURLRequest *)request { return narec(self)->request; }
- (WKNavigationType)navigationType { return (WKNavigationType)narec(self)->navType; }
- (WKFrameInfo *)sourceFrame { return narec(self)->sourceFrame; }
- (WKFrameInfo *)targetFrame { return narec(self)->sourceFrame; }
- (BOOL)shouldPerformDownload { return NO; }
@end

// Minimal declarations for the Foundation NSURLSession facade used below.
@interface NSURL (DWWebKit)
- (NSString *)absoluteString;
- (const char *)pathCString;
@end
@interface NSURLSessionDataTask (DWWebKit)
- (int)stateValue;
- (NSData *)dataObject;
@end
@interface NSURLSession (DWWebKit)
+ (NSURLSession *)sharedSession;
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url;
@end
@interface NSURLSessionDataTask (DWWebKitResume)
- (void)resume;
@end
@interface NSData (DWWebKit)
- (NSUInteger)length;
@end
@interface NSString (DWWebKit)
- (NSString *)initWithData:(NSData *)data encoding:(NSUInteger)enc;
- (BOOL)hasPrefix:(NSString *)prefix;
@end

@implementation WKWebsiteDataStore
+ (instancetype)defaultDataStore { return [[self alloc] init]; }
+ (instancetype)nonPersistentDataStore { WKWebsiteDataStore *s = [[self alloc] init]; [s setIsPersistent:NO]; return s; }
- (instancetype)init { self = [super init]; if (self) dsrec(self)->persistent = YES; return self; }
- (BOOL)isPersistent { return dsrec(self)->persistent; }
- (void)setIsPersistent:(BOOL)v { dsrec(self)->persistent = v; }
- (void)removeDataOfTypes:(NSSet<NSString *> *)types modifiedSince:(NSDate *)date completionHandler:(void (^)(void))handler { if (handler) handler(); }
@end

typedef struct { id obj; id scripts[32]; int n; id handlers[16]; id names[16]; int hn; } UCCRec;
static UCCRec gUCC[32]; static int gUCCN;
static UCCRec *uccrec(id o) { for (int i = 0; i < gUCCN; i++) if ((id)gUCC[i].obj == o) return &gUCC[i]; if (gUCCN < 32) { UCCRec *r = &gUCC[gUCCN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gUCC[0]; }
@implementation WKUserContentController
- (instancetype)init { self = [super init]; if (self) { uccrec(self); } return self; }
- (void)addUserScript:(WKUserScript *)script { UCCRec *r = uccrec(self); if (r->n < 32 && script) r->scripts[r->n++] = script; }
- (NSArray<WKUserScript *> *)userScripts { UCCRec *r = uccrec(self); NSMutableArray *a = [NSMutableArray array]; for (int i = 0; i < r->n; i++) [a addObject:r->scripts[i]]; return a; }
- (void)removeAllUserScripts { uccrec(self)->n = 0; }
- (void)addScriptMessageHandler:(id <WKScriptMessageHandler>)h name:(NSString *)name { UCCRec *r = uccrec(self); if (r->hn < 16) { r->handlers[r->hn] = h; r->names[r->hn] = [name copy]; r->hn++; } }
- (void)addScriptMessageHandler:(id <WKScriptMessageHandler>)h contentWorld:(WKContentWorld *)w name:(NSString *)name { [self addScriptMessageHandler:h name:name]; }
- (void)removeScriptMessageHandlerForName:(NSString *)name { UCCRec *r = uccrec(self); for (int i = 0; i < r->hn; i++) { if ([r->names[i] isEqualToString:name]) { for (int j = i; j + 1 < r->hn; j++) { r->handlers[j] = r->handlers[j+1]; r->names[j] = r->names[j+1]; } r->hn--; return; } } }
- (void)removeScriptMessageHandlerForName:(NSString *)name contentWorld:(WKContentWorld *)w { [self removeScriptMessageHandlerForName:name]; }
- (void)removeAllScriptMessageHandlers { uccrec(self)->hn = 0; }
- (void)removeAllScriptMessageHandlersFromContentWorld:(WKContentWorld *)w { uccrec(self)->hn = 0; }
@end

static void dw_call_delegate0(id del, SEL sel, WKWebView *wv, WKNavigation *nav) {
    if (!del) return;
    if (class_respondsToSelector(object_getClass(del), sel)) {
        ((void (*)(id, SEL, id, id))objc_msgSend)(del, sel, wv, nav);
    }
}
static void dw_call_delegateErr(id del, SEL sel, WKWebView *wv, WKNavigation *nav, NSError *err) {
    if (!del) return;
    if (class_respondsToSelector(object_getClass(del), sel)) {
        ((void (*)(id, SEL, id, id, id))objc_msgSend)(del, sel, wv, nav, err);
    }
}

static WKBackForwardList *dw_bfl(WKWebView *wv) {
    // one back/forward list per web view, kept in a side table
    static WKBackForwardList *lists[256];
    static id owners[256]; static int n;
    for (int i = 0; i < n; i++) if (owners[i] == wv) return lists[i];
    WKBackForwardList *l = [[WKBackForwardList alloc] init];
    bflrec(l)->webView = wv;
    if (n < 256) { owners[n] = wv; lists[n] = l; n++; }
    return l;
}

// Push a new history item for a committed load.
static void dw_history_push(WVRec *r, WKWebView *wv, NSURL *url, NSString *title, NSString *html) {
    if (!url) return;
    // drop forward entries
    for (int i = r->curIdx + 1; i < r->itemCount; i++) r->items[i] = nil;
    r->itemCount = r->curIdx + 1;
    if (r->itemCount >= 64) {
        for (int i = 1; i < 64; i++) r->items[i - 1] = r->items[i];
        r->itemCount = 63;
    }
    // WKBackForwardListItem's -init is NS_UNAVAILABLE in the SDK headers.
    id it = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("WKBackForwardListItem"), sel_registerName("alloc"));
    it = ((id (*)(id, SEL))objc_msgSend)(it, sel_registerName("init"));
    bfirec(it)->url = url; bfirec(it)->title = title; bfirec(it)->initialURL = url; bfirec(it)->html = html;
    r->items[r->itemCount++] = it;
    r->curIdx = r->itemCount - 1;
}

// Build the JS prelude that injects user scripts and window.webkit.messageHandlers.
static NSString *dw_js_prelude(WVRec *r, NSString *script) {
    NSMutableString *pre = [NSMutableString string];
    if (r->cfg && r->cfg.userContentController) {
        UCCRec *uc = uccrec(r->cfg.userContentController);
        for (int i = 0; i < uc->n; i++) {
            WKUserScript *us = (WKUserScript *)uc->scripts[i];
            if (usrec(us)->injectionTime == WKUserScriptInjectionTimeAtDocumentStart) {
                [pre appendString:usrec(us)->source ?: @""];
                [pre appendString:@";\n"];
            }
        }
    }
    [pre appendString:@"if (typeof window === 'undefined') { var window = this; }\n"];
    [pre appendString:@"function __dw_postMessage(n, m) { __dw_msgs = __dw_msgs + n + '\\x01' + String(m) + '\\n'; }\n"];
    if (r->cfg && r->cfg.userContentController) {
        UCCRec *uc = uccrec(r->cfg.userContentController);
        if (uc->hn > 0) {
            [pre appendString:@"window.webkit = { messageHandlers: {} };\n"];
            for (int i = 0; i < uc->hn; i++) {
                NSString *nm = (NSString *)uc->names[i];
                NSString *line = @"window.webkit.messageHandlers['";
                line = [line stringByAppendingString:nm];
                line = [line stringByAppendingString:@"'] = { postMessage: function(m) { __dw_postMessage('"];
                line = [line stringByAppendingString:nm];
                line = [line stringByAppendingString:@"', m); } };\n"];
                [pre appendString:line];
            }
        }
    }
    // user scripts at document end run after the page script is set up
    NSMutableString *suffix = [NSMutableString string];
    if (r->cfg && r->cfg.userContentController) {
        UCCRec *uc = uccrec(r->cfg.userContentController);
        for (int i = 0; i < uc->n; i++) {
            WKUserScript *us = (WKUserScript *)uc->scripts[i];
            if (usrec(us)->injectionTime == WKUserScriptInjectionTimeAtDocumentEnd) {
                [suffix appendString:usrec(us)->source ?: @""];
                [suffix appendString:@";\n"];
            }
        }
    }
    // Both documentStart and documentEnd scripts have already run by the time
    // evaluateJavaScript is called (the document is complete), so inject the
    // end scripts before the caller's script as well.
    NSString *all = pre;
    all = [all stringByAppendingString:suffix];
    all = [all stringByAppendingString:script ?: @""];
    all = [all stringByAppendingString:@"\n"];
    return all;
}

@implementation WKWebViewConfiguration
- (instancetype)init {
    self = [super init];
    if (self) {
        _websiteDataStore = [WKWebsiteDataStore defaultDataStore];
        _userContentController = [[WKUserContentController alloc] init];
    }
    return self;
}
@end

// ---- WKSnapshotConfiguration / WKPDFConfiguration -------------------------
typedef struct { id obj; CGRect rect; double snapshotWidth; BOOL afterScreenUpdates; } SnapCfgRec;
static SnapCfgRec gSnapCfg[16]; static int gSnapCfgN;
static SnapCfgRec *snapcfgrec(id o) {
    for (int i = 0; i < gSnapCfgN; i++) if ((id)gSnapCfg[i].obj == o) return &gSnapCfg[i];
    if (gSnapCfgN < 16) { SnapCfgRec *r = &gSnapCfg[gSnapCfgN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gSnapCfg[0];
}
@implementation WKSnapshotConfiguration
- (instancetype)init { self = [super init]; if (self) { snapcfgrec(self)->afterScreenUpdates = YES; } return self; }
- (CGRect)rect { return snapcfgrec(self)->rect; }
- (void)setRect:(CGRect)r { snapcfgrec(self)->rect = r; }
- (NSNumber *)snapshotWidth { double w = snapcfgrec(self)->snapshotWidth; return w > 0 ? [NSNumber numberWithDouble:w] : nil; }
- (void)setSnapshotWidth:(NSNumber *)n { snapcfgrec(self)->snapshotWidth = n ? [n doubleValue] : 0; }
- (BOOL)afterScreenUpdates { return snapcfgrec(self)->afterScreenUpdates; }
- (void)setAfterScreenUpdates:(BOOL)b { snapcfgrec(self)->afterScreenUpdates = b; }
- (id)copyWithZone:(void *)zone { (void)zone; return [[WKSnapshotConfiguration alloc] init]; }
@end

typedef struct { id obj; CGRect rect; BOOL transparent; } PDFCfgRec;
static PDFCfgRec gPdfCfg[16]; static int gPdfCfgN;
static PDFCfgRec *pdfcfgrec(id o) {
    for (int i = 0; i < gPdfCfgN; i++) if ((id)gPdfCfg[i].obj == o) return &gPdfCfg[i];
    if (gPdfCfgN < 16) { PDFCfgRec *r = &gPdfCfg[gPdfCfgN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gPdfCfg[0];
}
@implementation WKPDFConfiguration
- (instancetype)init { self = [super init]; if (self) { } return self; }
- (CGRect)rect { return pdfcfgrec(self)->rect; }
- (void)setRect:(CGRect)r { pdfcfgrec(self)->rect = r; }
- (BOOL)allowTransparentBackground { return pdfcfgrec(self)->transparent; }
- (void)setAllowTransparentBackground:(BOOL)b { pdfcfgrec(self)->transparent = b; }
- (id)copyWithZone:(void *)zone { (void)zone; return [[WKPDFConfiguration alloc] init]; }
@end

// Snapshot: render the page's background (body bgcolor / <title> text) into an
// RGBA bitmap and wrap it in an NSImage.  The rect/snapshotWidth of the
// configuration control the output size.
extern CGImageRef _dwCGImageCreateRGBA(const unsigned char *px, int w, int h);

static unsigned long dw_hex2(const char *p) {
    unsigned long v = 0;
    for (int i = 0; i < 6; i++) {
        char c = p[i]; v <<= 4;
        if (c >= '0' && c <= '9') v |= (unsigned long)(c - '0');
        else if (c >= 'a' && c <= 'f') v |= (unsigned long)(c - 'a' + 10);
        else if (c >= 'A' && c <= 'F') v |= (unsigned long)(c - 'A' + 10);
    }
    return v;
}
static void dw_body_bg(WVRec *r, double *rr, double *gg, double *bb) {
    *rr = 1; *gg = 1; *bb = 1;
    const char *h = r->html ? [r->html UTF8String] : NULL;
    if (!h) return;
    const char *b = strstr(h, "<body");
    if (!b) return;
    const char *bg = strstr(b, "bgcolor=");
    if (!bg) return;
    const char *q = strchr(bg, '"'); if (!q) q = strchr(bg, '\'');
    if (!q) return;
    const char *hx = q + 1;
    if (*hx == '#') hx++;
    char hex[8] = {0};
    for (int i = 0; i < 6 && hx[i] && hx[i] != '"'; i++) hex[i] = hx[i];
    if (strlen(hex) == 6) { unsigned long v = dw_hex2(hex); *rr = ((v >> 16) & 0xff) / 255.0; *gg = ((v >> 8) & 0xff) / 255.0; *bb = (v & 0xff) / 255.0; }
}

@implementation WKWebView
- (instancetype)initWithFrame:(CGRect)frame configuration:(WKWebViewConfiguration *)configuration {
    self = [super init];
    if (self) {
        WVRec *r = wvrec(self);
        r->cfg = configuration ?: [[WKWebViewConfiguration alloc] init];
        r->html = @"";
    }
    return self;
}
- (WKWebViewConfiguration *)configuration { return wvrec(self)->cfg; }
- (id<WKNavigationDelegate>)navigationDelegate { return wvrec(self)->navDelegate; }
- (void)setNavigationDelegate:(id<WKNavigationDelegate>)d { wvrec(self)->navDelegate = d; }
- (id<WKUIDelegate>)UIDelegate { return wvrec(self)->uiDelegate; }
- (void)setUIDelegate:(id<WKUIDelegate>)d { wvrec(self)->uiDelegate = d; }
- (WKBackForwardList *)backForwardList { return dw_bfl(self); }
- (NSString *)title { return wvrec(self)->title; }
- (NSURL *)URL { return wvrec(self)->url; }
- (BOOL)isLoading { return wvrec(self)->loading; }
- (double)estimatedProgress { return wvrec(self)->progress; }
- (NSString *)html { return wvrec(self)->html ?: @""; }
- (BOOL)canGoBack { WVRec *r = wvrec(self); return r->curIdx > 0; }
- (BOOL)canGoForward { WVRec *r = wvrec(self); return r->curIdx >= 0 && r->curIdx + 1 < r->itemCount; }
- (BOOL)hasOnlySecureContent { return NO; }
- (BOOL)allowsBackForwardNavigationGestures { return NO; }
- (void)setAllowsBackForwardNavigationGestures:(BOOL)b { (void)b; }
- (BOOL)allowsLinkPreview { return YES; }
- (void)setAllowsLinkPreview:(BOOL)b { (void)b; }
- (NSString *)customUserAgent { return nil; }
- (void)setCustomUserAgent:(NSString *)ua { (void)ua; }
- (CGFloat)pageZoom { return 1.0; }
- (void)setPageZoom:(CGFloat)z { (void)z; }
- (BOOL)isInspectable { return NO; }
- (void)setInspectable:(BOOL)b { (void)b; }
+ (BOOL)handlesURLScheme:(NSString *)urlScheme { return NO; }

// Extract <title> from an HTML string into r->title.
static void dw_set_title_from_html(WVRec *r, NSString *h) {
    const char *cs = [h UTF8String];
    r->title = nil;
    if (!cs) return;
    const char *t1 = strstr(cs, "<title>");
    if (t1) {
        t1 += 7;
        const char *t2 = strstr(t1, "</title>");
        if (t2) {
            size_t n = (size_t)(t2 - t1);
            char *buf = (char*)malloc(n + 1);
            memcpy(buf, t1, n); buf[n] = 0;
            r->title = [NSString stringWithUTF8String:buf];
            free(buf);
        }
    }
}

// Make a WKNavigation and run the delegate lifecycle.
static WKNavigation *dw_nav_begin(WKWebView *wv, NSURL *url) {
    WVRec *r = wvrec(wv);
    WKNavigation *nav = [[WKNavigation alloc] init];
    wvnavrec(nav)->webView = wv;
    id del = r->navDelegate;
    // WKNavigationAction
    WKNavigationAction *action = [[WKNavigationAction alloc] init];
    WKFrameInfo *fi = [[WKFrameInfo alloc] init];
    firec(fi)->mainFrame = YES;
    NSURLRequest *req = [NSURLRequest requestWithURL:url];
    firec(fi)->request = req;
    narec(action)->request = req;
    narec(action)->sourceFrame = fi;
    __block BOOL allowed = YES;
    if (del && class_respondsToSelector(object_getClass(del), sel_registerName("webView:decidePolicyForNavigationAction:decisionHandler:"))) {
        ((void (*)(id, SEL, id, id, void (^)(NSInteger)))objc_msgSend)(del, sel_registerName("webView:decidePolicyForNavigationAction:decisionHandler:"), wv, action, ^(NSInteger policy) { if (policy != 1) allowed = NO; });
    }
    if (!allowed) return nil;
    dw_call_delegate0(del, sel_registerName("webView:didStartProvisionalNavigation:"), wv, nav);
    dw_call_delegate0(del, sel_registerName("webView:didCommitNavigation:"), wv, nav);
    return nav;
}
static void dw_nav_finish(WKWebView *wv, WKNavigation *nav) {
    WVRec *r = wvrec(wv);
    dw_history_push(r, wv, r->url, r->title, r->html);
    dw_call_delegate0(r->navDelegate, sel_registerName("webView:didFinishNavigation:"), wv, nav);
}

- (WKNavigation *)loadHTMLString:(NSString *)string baseURL:(NSURL *)baseURL {
    WVRec *r = wvrec(self);
    NSString *h = string ?: @"";
    WKNavigation *nav = dw_nav_begin(self, baseURL);
    if (r->navDelegate && nav == nil) { r->loading = NO; r->progress = 1.0; return nil; }
    r->html = h; r->url = baseURL; r->loading = NO; r->progress = 1.0;
    dw_set_title_from_html(r, h);
    dw_nav_finish(self, nav ?: [[WKNavigation alloc] init]);
    return nav;
}
- (WKNavigation *)loadRequest:(NSURLRequest *)request {
    WVRec *r = wvrec(self);
    NSURL *u = request.URL;
    WKNavigation *nav = dw_nav_begin(self, u);
    if (r->navDelegate && nav == nil) { r->loading = NO; r->progress = 1.0; return nil; }
    r->url = u;
    r->progress = 0.5;
    NSString *abs = [u absoluteString];
    if (abs && ([abs hasPrefix:@"http://"] || [abs hasPrefix:@"https://"])) {
        NSURLSessionDataTask *t = [[NSURLSession sharedSession] dataTaskWithURL:u];
        [t resume];
        for (int i = 0; i < 20000; i++) {
            if ([t stateValue] == 2) break;
            usleep(1000);
        }
        NSData *d = [t dataObject];
        if (d && [d length] > 0) {
            NSString *html = [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding];
            if (!html) html = [[NSString alloc] initWithData:d encoding:NSISOLatin1StringEncoding];
            if (html) {
                r->html = html;
                dw_set_title_from_html(r, html);
            }
        }
        r->loading = NO;
        r->progress = 1.0;
        dw_nav_finish(self, nav ?: [[WKNavigation alloc] init]);
        return nav;
    }
    r->loading = NO;
    r->progress = 1.0;
    dw_nav_finish(self, nav ?: [[WKNavigation alloc] init]);
    return nav;
}
- (WKNavigation *)loadFileURL:(NSURL *)URL allowingReadAccessToURL:(NSURL *)readAccessURL {
    NSData *d = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:[URL pathCString]]];
    NSString *html = d ? [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] : nil;
    return [self loadHTMLString:html ?: @"" baseURL:URL];
}
- (WKNavigation *)loadData:(NSData *)data MIMEType:(NSString *)MIMEType characterEncodingName:(NSString *)characterEncodingName baseURL:(NSURL *)baseURL {
    NSString *html = nil;
    if (data && [data length] > 0) html = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
    return [self loadHTMLString:html ?: @"" baseURL:baseURL];
}
- (WKNavigation *)loadSimulatedRequest:(NSURLRequest *)request responseHTMLString:(NSString *)string {
    return [self loadHTMLString:string baseURL:request.URL];
}
- (WKNavigation *)reload {
    WVRec *r = wvrec(self);
    if (!r->url) return nil;
    WKNavigation *nav = dw_nav_begin(self, r->url);
    if (r->navDelegate && nav == nil) return nil;
    dw_call_delegate0(r->navDelegate, sel_registerName("webView:didFinishNavigation:"), self, nav);
    return nav;
}
- (WKNavigation *)reloadFromOrigin { return [self reload]; }
- (WKNavigation *)goBack {
    WVRec *r = wvrec(self);
    if (r->curIdx <= 0) return nil;
    WKNavigation *nav = dw_nav_begin(self, bfirec(r->items[r->curIdx - 1])->url);
    if (r->navDelegate && nav == nil) return nil;
    r->curIdx -= 1;
    r->url = bfirec(r->items[r->curIdx])->url;
    r->title = bfirec(r->items[r->curIdx])->title;
    r->html = bfirec(r->items[r->curIdx])->html ?: @"";
    dw_call_delegate0(r->navDelegate, sel_registerName("webView:didFinishNavigation:"), self, nav);
    return nav;
}
- (WKNavigation *)goForward {
    WVRec *r = wvrec(self);
    if (r->curIdx + 1 >= r->itemCount) return nil;
    WKNavigation *nav = dw_nav_begin(self, bfirec(r->items[r->curIdx + 1])->url);
    if (r->navDelegate && nav == nil) return nil;
    r->curIdx += 1;
    r->url = bfirec(r->items[r->curIdx])->url;
    r->title = bfirec(r->items[r->curIdx])->title;
    r->html = bfirec(r->items[r->curIdx])->html ?: @"";
    dw_call_delegate0(r->navDelegate, sel_registerName("webView:didFinishNavigation:"), self, nav);
    return nav;
}
- (WKNavigation *)goToBackForwardListItem:(WKBackForwardListItem *)item {
    WVRec *r = wvrec(self);
    for (int i = 0; i < r->itemCount; i++) if (r->items[i] == item) {
        WKNavigation *nav = dw_nav_begin(self, bfirec(item)->url);
        if (r->navDelegate && nav == nil) return nil;
        r->curIdx = i;
        r->url = bfirec(item)->url; r->title = bfirec(item)->title; r->html = bfirec(item)->html ?: @"";
        dw_call_delegate0(r->navDelegate, sel_registerName("webView:didFinishNavigation:"), self, nav);
        return nav;
    }
    return nil;
}
- (void)stopLoading { wvrec(self)->loading = NO; }
// Strip tags from HTML to approximate document.body.textContent.
static void dw_strip_tags(const char *h, char *out, size_t cap) {
    size_t o = 0;
    int inTag = 0;
    for (const char *p = h; *p && o + 1 < cap; p++) {
        if (*p == '<') { inTag = 1; continue; }
        if (*p == '>') { inTag = 0; continue; }
        if (!inTag && *p != '\n' && *p != '\r' && *p != '\t') out[o++] = *p;
    }
    out[o] = 0;
}
- (void)evaluateJavaScript:(NSString *)script completionHandler:(void (^)(id, NSError *))handler {
    if (!handler) return;
    WVRec *r = wvrec(self);
    duk_context *ctx = duk_create_heap_default();
    if (!ctx) { handler(nil, nil); return; }
    NSString *title = r->title ?: @"";
    NSString *html = r->html ?: @"";
    char *text = (char *)malloc([html length] + 8);
    dw_strip_tags([html UTF8String] ?: "", text, [html length] + 8);
    duk_push_string(ctx, [title UTF8String]);
    duk_put_global_string(ctx, "__dw_title");
    duk_push_string(ctx, [html UTF8String]);
    duk_put_global_string(ctx, "__dw_html");
    duk_push_string(ctx, text);
    duk_put_global_string(ctx, "__dw_text");
    free(text);
    // postMessage handler: record messages in __dw_msgs and notify native handlers.
    duk_push_string(ctx, "");
    duk_put_global_string(ctx, "__dw_msgs");
    duk_eval_string(ctx,
        "var __dw_doc = { title: __dw_title, body: { innerHTML: __dw_html, textContent: __dw_text, innerText: __dw_text, style: {} }, documentElement: { outerHTML: __dw_html, innerHTML: __dw_html }, readyState: 'complete', cookie: '', URL: 'about:blank' };"
        "function __dw_find(id) {"
        "  var h = __dw_doc.body.innerHTML;"
        "  var keys = ['id', 'name'];"
        "  for (var ki = 0; ki < keys.length; ki++) {"
        "    var needle = keys[ki] + '=';"
        "    var pos = 0;"
        "    while (true) {"
        "      var p = h.indexOf(needle, pos); if (p < 0) break;"
        "      var q = p + needle.length; var ch = h.charAt(q);"
        "      if (ch === '\"' || ch === \"'\") { var v = h.substring(q + 1, h.indexOf(ch, q + 1)); if (v === id) {"
        "        var s = h.indexOf('>', p); var e = h.indexOf('<', s + 1); if (s < 0) return null; if (e < 0) e = h.length;"
        "        var inner = h.substring(s + 1, e);"
        "        return { id: id, innerHTML: inner, innerText: inner, textContent: inner, value: inner, style: {} };"
        "      } }"
        "      pos = q;"
        "    }"
        "  }"
        "  return null;"
        "}"
        "var document = { get title() { return __dw_doc.title; }, get body() { return __dw_doc.body; }, get documentElement() { return __dw_doc.documentElement; }, get readyState() { return 'complete'; }, getElementById: __dw_find, querySelector: function(sel) { return __dw_find(sel.replace('#', '').replace('.', '')); }, addEventListener: function() {}, cookie: '', URL: 'about:blank' };");
    duk_pop(ctx);
    NSString *full = dw_js_prelude(r, script);
    duk_eval_string(ctx, [full UTF8String]);
    const char *res = duk_safe_to_string(ctx, -1);
    NSString *out = res ? [NSString stringWithUTF8String:res] : nil;
    duk_pop(ctx);
    // Dispatch recorded postMessage calls to native script message handlers.
    if (r->cfg && r->cfg.userContentController) {
        UCCRec *uc = uccrec(r->cfg.userContentController);
        if (uc->hn > 0) {
            duk_get_global_string(ctx, "__dw_msgs");
            if (duk_is_string(ctx, -1)) {
                const char *msgs = duk_get_string(ctx, -1);
                // format: "name\u0001body\n" repeated (body is JSON text)
                if (msgs) {
                    const char *p = msgs;
                    while (*p) {
                        const char *nl = strchr(p, '\n'); if (!nl) break;
                        const char *sep = strchr(p, '\x01');
                        if (sep && sep < nl) {
                            char nm[128]; size_t nl_len = (size_t)(sep - p); if (nl_len >= sizeof nm) nl_len = sizeof nm - 1;
                            memcpy(nm, p, nl_len); nm[nl_len] = 0;
                            char bd[1024]; size_t bl = (size_t)(nl - sep - 1); if (bl >= sizeof bd) bl = sizeof bd - 1;
                            memcpy(bd, sep + 1, bl); bd[bl] = 0;
                            for (int i = 0; i < uc->hn; i++) {
                                if ([uc->names[i] isEqualToString:[NSString stringWithUTF8String:nm]]) {
                                    WKScriptMessage *m = [[WKScriptMessage alloc] init];
                                    smrec(m)->body = [NSString stringWithUTF8String:bd];
                                    smrec(m)->webView = self;
                                    smrec(m)->name = uc->names[i];
                                    id h = uc->handlers[i];
                                    SEL sel = sel_registerName("userContentController:didReceiveScriptMessage:");
                                    if (class_respondsToSelector(object_getClass(h), sel)) {
                                        ((void (*)(id, SEL, id, id))objc_msgSend)(h, sel, r->cfg.userContentController, m);
                                    }
                                }
                            }
                        }
                        p = nl + 1;
                    }
                }
            }
            duk_pop(ctx);
        }
    }
    duk_destroy_heap(ctx);
    handler(out, nil);
}
- (void)findString:(NSString *)string withConfiguration:(WKFindConfiguration *)configuration completionHandler:(void (^)(WKFindResult *))completionHandler {
    if (!completionHandler) return;
    WVRec *r = wvrec(self);
    NSString *html = r->html ?: @"";
    char *text = (char *)malloc([html length] + 8);
    dw_strip_tags([html UTF8String] ?: "", text, [html length] + 8);
    BOOL found = (string && strstr(text, [string UTF8String]) != NULL);
    free(text);
    completionHandler([[WKFindResult alloc] initWithMatch:found]);
}
// ---- P3.6: minimal CSS block-box layout + paint for snapshots --------------
// Recognises <tag style="..."> / <tag bgcolor="..."> blocks for div/p/h1/h2/
// header/footer/section with width/height/background-color/color/margin/
// padding (px values), lays them out top-to-bottom (block flow) and paints
// the background + a text-color bar representing the text content.
static unsigned long dw_css_hex(const char *v) {
    while (*v == ' ' || *v == '#') v++;
    unsigned long x = 0; int n = 0;
    for (; n < 6; n++) {
        char c = v[n];
        int d;
        if (c >= '0' && c <= '9') d = c - '0';
        else if (c >= 'a' && c <= 'f') d = c - 'a' + 10;
        else if (c >= 'A' && c <= 'F') d = c - 'A' + 10;
        else break;
        x = (x << 4) | (unsigned long)d;
    }
    if (n == 3) { // #rgb shorthand
        unsigned long r = (x >> 8) & 0xf, g = (x >> 4) & 0xf, b = x & 0xf;
        return (r << 20) | (g << 12) | (b << 4);
    }
    return x & 0xffffff;
}
static int dw_css_px(const char *style, const char *key, int def) {
    char pat[32]; snprintf(pat, sizeof pat, "%s:", key);
    const char *p = strstr(style, pat);
    if (!p) return def;
    p += strlen(pat);
    while (*p == ' ') p++;
    if (strncmp(p, "none", 4) == 0) return 0;
    int v = 0, any = 0;
    while (*p >= '0' && *p <= '9') { v = v * 10 + (*p - '0'); p++; any = 1; }
    return any ? v : def;
}
static void dw_css_color(const char *style, const char *key, int *r, int *g, int *b, int *has) {
    char pat[32]; snprintf(pat, sizeof pat, "%s:", key);
    const char *p = strstr(style, pat);
    if (!p) return;
    p += strlen(pat);
    while (*p == ' ') p++;
    if (*p == '#') {
        unsigned long v = dw_css_hex(p + 1);
        *r = (int)((v >> 16) & 0xff); *g = (int)((v >> 8) & 0xff); *b = (int)(v & 0xff); *has = 1;
    } else if (strncmp(p, "rgb(", 4) == 0) {
        int rr = 0, gg = 0, bb = 0;
        sscanf(p + 4, "%d,%d,%d", &rr, &gg, &bb);
        *r = rr; *g = gg; *b = bb; *has = 1;
    }
}
extern void dw_css40_render(const char *html, unsigned char *px, int W, int H);
static void dw_render_html_boxes(NSString *html, unsigned char *px, int W, int H) {
    if (!html || !px) return;
    const char *h = [html UTF8String];
    if (!h) return;
    dw_css40_render(h, px, W, H);
    return;
}
static void dw_render_html_boxes_legacy(NSString *html, unsigned char *px, int W, int H) {
    if (!html || !px) return;
    const char *h = [html UTF8String];
    if (!h) return;
    int y = 0;
    const char *p = h;
    while (*p && y < H) {
        const char *lt = strchr(p, '<');
        if (!lt) break;
        const char *gt = strchr(lt, '>');
        if (!gt) break;
        char tag[512];
        size_t tl = (size_t)(gt - lt - 1);
        if (tl >= sizeof tag) tl = sizeof tag - 1;
        memcpy(tag, lt + 1, tl); tag[tl] = 0;
        // skip closing tags / doctype / comments
        if (tag[0] != '/' && tag[0] != '!') {
            char name[24] = {0};
            int k = 0;
            while (tag[k] && tag[k] != ' ' && k < 23) { name[k] = tag[k]; k++; }
            name[k] = 0;
            int block = !strcmp(name, "div") || !strcmp(name, "p") || !strcmp(name, "h1") || !strcmp(name, "h2") ||
                        !strcmp(name, "header") || !strcmp(name, "footer") || !strcmp(name, "section") || !strcmp(name, "body");
            if (block) {
                char style[256] = {0};
                const char *st = strstr(tag, "style=");
                if (st) {
                    const char *q = strchr(st, '"');
                    if (!q) q = strchr(st, '\'');
                    if (q) { char qc = *q; const char *e = strchr(q + 1, qc); if (e) { size_t sl = (size_t)(e - q - 1); if (sl >= sizeof style) sl = sizeof style - 1; memcpy(style, q + 1, sl); style[sl] = 0; } }
                }
                int bgR = -1, bgG = -1, bgB = -1, bgHas = 0;
                dw_css_color(style, "background-color", &bgR, &bgG, &bgB, &bgHas);
                if (!bgHas) {
                    const char *bg = strstr(tag, "bgcolor=");
                    if (bg) { const char *q = strchr(bg, '"'); if (!q) q = strchr(bg, '\''); if (q) { unsigned long v = dw_css_hex(q + 1); bgR = (int)((v >> 16) & 0xff); bgG = (int)((v >> 8) & 0xff); bgB = (int)(v & 0xff); bgHas = 1; } }
                }
                int mt = dw_css_px(style, "margin-top", dw_css_px(style, "margin", 0));
                int mb = dw_css_px(style, "margin-bottom", dw_css_px(style, "margin", 0));
                int mh = dw_css_px(style, "height", 0);
                int mw = dw_css_px(style, "width", W);
                if (mw > W) mw = W;
                y += mt;
                if (bgHas) {
                    for (int yy = y; yy < y + mh && yy < H; yy++)
                        for (int xx = 0; xx < mw; xx++) {
                            unsigned char *q = px + ((size_t)yy * W + xx) * 4;
                            q[0] = (unsigned char)bgR; q[1] = (unsigned char)bgG; q[2] = (unsigned char)bgB; q[3] = 255;
                        }
                }
                // text content between this tag and its closing tag: paint a
                // text-coloured bar (default black) inside the box
                const char *close = strstr(gt, "</");
                if (close && close > gt) {
                    int tR = 0, tG = 0, tB = 0, tHas = 0;
                    dw_css_color(style, "color", &tR, &tG, &tB, &tHas);
                    if (!tHas) { tR = 0; tG = 0; tB = 0; }
                    int hasText = 0;
                    for (const char *c = gt + 1; c < close; c++) { if (*c != ' ' && *c != '\n' && *c != '\t' && *c != '<') { hasText = 1; break; } }
                    if (hasText && mh >= 6) {
                        int barH = mh / 3; if (barH < 3) barH = 3;
                        int barY = y + (mh - barH) / 2;
                        int barW = mw * 2 / 3; if (barW < 4) barW = 4;
                        for (int yy = barY; yy < barY + barH && yy < H; yy++)
                            for (int xx = 4; xx < 4 + barW && xx < W; xx++) {
                                if (yy < 0) continue;
                                unsigned char *q = px + ((size_t)yy * W + xx) * 4;
                                q[0] = (unsigned char)tR; q[1] = (unsigned char)tG; q[2] = (unsigned char)tB; q[3] = 255;
                            }
                    }
                }
                y += mh + mb;
            }
        }
        p = gt + 1;
    }
}

- (void)takeSnapshotWithConfiguration:(WKSnapshotConfiguration *)snapshotConfiguration completionHandler:(void (^)(NSImage *, NSError *))completionHandler {
    WVRec *r = wvrec(self);
    int w = 320, h = 240;
    if (snapshotConfiguration) {
        CGRect rc = [snapshotConfiguration rect];
        if (rc.size.width > 0 && rc.size.height > 0) { w = (int)rc.size.width; h = (int)rc.size.height; }
        NSNumber *sw = [snapshotConfiguration snapshotWidth];
        if (sw) {
            double target = [sw doubleValue];
            if (target > 0) { h = (int)((double)h * target / w + 0.5); w = (int)target; }
        }
    }
    if (w < 1) w = 1;
    if (h < 1) h = 1;
    double br, bg, bb;
    dw_body_bg(r, &br, &bg, &bb);
    // page background: <body bgcolor> when present, else white (CSS canvas)
    const char *htmlStr = r->html ? [r->html UTF8String] : NULL;
    const char *bodyTag = htmlStr ? strstr(htmlStr, "<body") : NULL;
    int hasBodyBg = bodyTag && strstr(bodyTag, "bgcolor=") != NULL && strstr(bodyTag, "bgcolor=") < strchr(bodyTag, '>');
    if (!hasBodyBg) { br = 1; bg = 1; bb = 1; }
    unsigned char *px = (unsigned char *)malloc((size_t)w * h * 4);
    for (int i = 0; i < w * h; i++) { px[i*4] = (unsigned char)(br * 255 + 0.5); px[i*4+1] = (unsigned char)(bg * 255 + 0.5); px[i*4+2] = (unsigned char)(bb * 255 + 0.5); px[i*4+3] = 255; }
    // P3.6: render the page's simple block boxes (div/p/h1 with inline
    // background-color / color and margin) so snapshots reflect CSS layout;
    // the <title> bar is painted first so page content can cover it.
    if (r->title && [r->title length] > 0) {
        int bh = h / 6; if (bh < 4) bh = 4;
        for (int y = 0; y < bh && y < h; y++) for (int x = 0; x < w; x++) { unsigned char *p = px + ((size_t)y * w + x) * 4; p[0] = 40; p[1] = 60; p[2] = 120; }
    }
    dw_render_html_boxes(r->html, px, w, h);
    CGImageRef cg = _dwCGImageCreateRGBA(px, w, h);
    free(px);
    NSImage *img = nil;
    if (cg) img = [[NSImage alloc] initWithCGImage:cg size:NSMakeSize(w, h)];
    if (completionHandler) completionHandler(img, nil);
}

- (void)createPDFWithConfiguration:(WKPDFConfiguration *)pdfConfiguration completionHandler:(void (^)(NSData *, NSError *))completionHandler {
    WVRec *r = wvrec(self);
    char path[512];
    const char *tmp = getenv("TMPDIR"); if (!tmp || !*tmp) tmp = "/tmp";
    snprintf(path, sizeof path, "%s/dw_webkit_%p.pdf", tmp, (__bridge void *)self);
    CGRect box = CGRectMake(0, 0, 320, 240);
    if (pdfConfiguration) { CGRect rc = [pdfConfiguration rect]; if (rc.size.width > 0 && rc.size.height > 0) box = rc; }
    // create a file URL for the PDF context
    // Build the CFURL from a POSIX path string (CFURLCreateWithFileSystemPath);
    // the ObjC NSURL's path lookup is not used by the PDF writer.
    void *cpath = CFStringCreateWithCString(NULL, path, 0x08000100);
    void *url = cpath ? CFURLCreateWithFileSystemPath(NULL, cpath, 0, 0) : NULL;
    void *ctx = url ? CGPDFContextCreateWithURL(url, &box, NULL) : NULL;
    NSData *out = nil;
    if (ctx) {
        CGPDFContextBeginPage(ctx, NULL);
        double br, bg, bb;
        dw_body_bg(r, &br, &bg, &bb);
        CGContextSetRGBFillColor(ctx, br, bg, bb, 1);
        CGContextFillRect(ctx, box);
        if (r->title && [r->title length] > 0) {
            CGContextSetRGBStrokeColor(ctx, 0.2, 0.2, 0.2, 1);
            CGContextSetLineWidth(ctx, 1);
            CGContextStrokeRect(ctx, CGRectMake(4, 4, box.size.width - 8, box.size.height - 8));
        }
        CGPDFContextEndPage(ctx);
        CGPDFContextClose(ctx);
        out = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]];
        if (!out) out = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]];
        remove(path);
    }
    if (completionHandler) completionHandler(out, nil);
}
- (void)createWebArchiveDataWithCompletionHandler:(void (^)(NSData *, NSError *))completionHandler {
    if (completionHandler) completionHandler(nil, nil);
}
@end
