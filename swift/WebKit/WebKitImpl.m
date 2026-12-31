#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <WebKit/WebKit.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include "duktape.h"

// State side tables in plain C (avoids depending on Foundation collections in
// the runtime's early init path).
#define MAXOBJ 256
typedef struct { id obj; BOOL persistent; } DSRec;
static DSRec gDS[MAXOBJ]; static int gDSN;
static DSRec *dsrec(id o) { for (int i = 0; i < gDSN; i++) if (gDS[i].obj == o) return &gDS[i]; if (gDSN < MAXOBJ) { gDS[gDSN].obj = o; gDS[gDSN].persistent = YES; return &gDS[gDSN++]; } return &gDS[0]; }

typedef struct { id obj; WKWebViewConfiguration *cfg; NSString *title; NSURL *url; BOOL loading; double progress; NSString *html; } WVRec;
static WVRec gWV[MAXOBJ]; static int gWVN;
static WVRec *wvrec(id o) { for (int i = 0; i < gWVN; i++) if (gWV[i].obj == o) return &gWV[i]; if (gWVN < MAXOBJ) { WVRec *r = &gWV[gWVN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gWV[0]; }

// Minimal declarations for the Foundation NSURLSession facade used below.
@interface NSURL (DWWebKit)
- (NSString *)absoluteString;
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

@implementation WKUserContentController
- (instancetype)init { self = [super init]; if (self) { } return self; }
- (void)addUserScript:(WKUserScript *)script {}
- (void)removeAllUserScripts {}
@end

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
- (NSString *)title { return wvrec(self)->title; }
- (NSURL *)URL { return wvrec(self)->url; }
- (BOOL)isLoading { return wvrec(self)->loading; }
- (double)estimatedProgress { return wvrec(self)->progress; }
- (NSString *)html { return wvrec(self)->html ?: @""; }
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

- (void)loadHTMLString:(NSString *)string baseURL:(NSURL *)baseURL {
    WVRec *r = wvrec(self);
    NSString *h = string ?: @"";
    r->html = h; r->url = baseURL; r->loading = NO; r->progress = 1.0;
    dw_set_title_from_html(r, h);
}
- (void)loadRequest:(NSURLRequest *)request {
    WVRec *r = wvrec(self);
    NSURL *u = request.URL;
    r->url = u;
    r->progress = 0.5;
    NSString *abs = [u absoluteString];
    if (abs && ([abs hasPrefix:@"http://"] || [abs hasPrefix:@"https://"])) {
        // Real network load: NSURLSession's dataTask runs the blocking HTTP(S)
        // transfer on a worker thread; wait for it here (WebKit's own load is
        // asynchronous, but a synchronous page load is enough for the facade).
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
        return;
    }
    r->loading = NO;
    r->progress = 1.0;
}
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
    duk_context *ctx = duk_create_heap_default();
    if (!ctx) { handler(nil, nil); return; }
    // Expose a DOM: document.title / document.body.innerHTML/ textContent /
    // document.documentElement.outerHTML / document.getElementById (by id or
    // name) with innerHTML/textContent/value attributes read from the HTML.
    NSString *title = wvrec(self)->title ?: @"";
    NSString *html = wvrec(self)->html ?: @"";
    char *text = (char *)malloc([html length] + 8);
    dw_strip_tags([html UTF8String] ?: "", text, [html length] + 8);
    duk_push_string(ctx, [title UTF8String]);
    duk_put_global_string(ctx, "__dw_title");
    duk_push_string(ctx, [html UTF8String]);
    duk_put_global_string(ctx, "__dw_html");
    duk_push_string(ctx, text);
    duk_put_global_string(ctx, "__dw_text");
    free(text);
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
    duk_eval_string(ctx, script ? [script UTF8String] : "");
    const char *res = duk_safe_to_string(ctx, -1);
    NSString *out = res ? [NSString stringWithUTF8String:res] : nil;
    duk_pop(ctx);
    duk_destroy_heap(ctx);
    handler(out, nil);
}
- (void)reload {}
- (void)stopLoading { wvrec(self)->loading = NO; }
@end
