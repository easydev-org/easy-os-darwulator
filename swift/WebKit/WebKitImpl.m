#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <WebKit/WebKit.h>
#include <stdlib.h>
#include <string.h>

// State side tables in plain C (avoids depending on Foundation collections in
// the runtime's early init path).
#define MAXOBJ 256
typedef struct { id obj; BOOL persistent; } DSRec;
static DSRec gDS[MAXOBJ]; static int gDSN;
static DSRec *dsrec(id o) { for (int i = 0; i < gDSN; i++) if (gDS[i].obj == o) return &gDS[i]; if (gDSN < MAXOBJ) { gDS[gDSN].obj = o; gDS[gDSN].persistent = YES; return &gDS[gDSN++]; } return &gDS[0]; }

typedef struct { id obj; WKWebViewConfiguration *cfg; NSString *title; NSURL *url; BOOL loading; double progress; NSString *html; } WVRec;
static WVRec gWV[MAXOBJ]; static int gWVN;
static WVRec *wvrec(id o) { for (int i = 0; i < gWVN; i++) if (gWV[i].obj == o) return &gWV[i]; if (gWVN < MAXOBJ) { WVRec *r = &gWV[gWVN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gWV[0]; }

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
- (void)loadHTMLString:(NSString *)string baseURL:(NSURL *)baseURL {
    WVRec *r = wvrec(self);
    NSString *h = string ?: @"";
    r->html = h; r->url = baseURL; r->loading = NO; r->progress = 1.0;
    const char *cs = [h UTF8String];
    if (cs) {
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
}
- (void)loadRequest:(NSURLRequest *)request {
    WVRec *r = wvrec(self); r->url = request.URL; r->loading = NO; r->progress = 1.0;
}
- (void)evaluateJavaScript:(NSString *)script completionHandler:(void (^)(id, NSError *))handler {
    if (handler) handler([self html], nil);
}
- (void)reload {}
- (void)stopLoading { wvrec(self)->loading = NO; }
@end
