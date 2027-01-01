// P3.6 WebKit CSS layout depth gate: block flow with margin/padding/border/
// width/height, inline spans (own colour/background, wrapping), display:flex
// row, nested boxes and display:none — rendered into WKWebView snapshots.
#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#include <stdio.h>
#include <string.h>

extern const unsigned char *_dwCGImageCopyPixels(void *img, int *w, int *h);
extern void *_dwNSImageGetCGImage(void *img);

static void style_rgb(const unsigned char *p, int W, int x, int y, int *r, int *g, int *b) {
    int i = (y * W + x) * 4;
    *r = p[i]; *g = p[i + 1]; *b = p[i + 2];
}
static int is_rgb(const unsigned char *p, int W, int x, int y, int r, int g, int b) {
    int pr, pg, pb; style_rgb(p, W, x, y, &pr, &pg, &pb);
    return pr == r && pg == g && pb == b;
}

int main(void) {
    @autoreleasepool {
        WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
        WKWebView *wv = [[WKWebView alloc] initWithFrame:CGRectMake(0, 0, 160, 120) configuration:cfg];

        // 1) margin-left + padding + border + nested box
        [wv loadHTMLString:@"<html><body bgcolor=\"#ffffff\">"
            "<div style=\"margin-left:10px;margin-top:5px;width:100px;height:30px;padding-left:8px;padding-top:4px;border:2px solid #0000ff;background-color:#ff0000\">"
            "<div style=\"width:20px;height:10px;background-color:#00ff00\"></div>"
            "</div></body></html>" baseURL:nil];
        WKSnapshotConfiguration *sc = [[WKSnapshotConfiguration alloc] init];
        sc.rect = CGRectMake(0, 0, 160, 120);
        __block NSImage *img = nil;
        [wv takeSnapshotWithConfiguration:sc completionHandler:^(NSImage *i, NSError *e) { img = i; }];
        void *cg = img ? _dwNSImageGetCGImage((__bridge void *)img) : NULL;
        int W = 0, H = 0;
        const unsigned char *p = cg ? _dwCGImageCopyPixels(cg, &W, &H) : NULL;
        if (p) {
            // border at (10,5) is blue; outside is white; padding area red; nested green at (10+2+8, 5+2+4)
            printf("box=border=%d,%d,%d outside=%d,%d,%d pad=%d,%d,%d nested=%d,%d,%d at=(%d,%d)\n",
                   p[(5*W+10)*4], p[(5*W+10)*4+1], p[(5*W+10)*4+2],
                   p[(5*W+2)*4], p[(5*W+2)*4+1], p[(5*W+2)*4+2],
                   p[(15*W+13)*4], p[(15*W+13)*4+1], p[(15*W+13)*4+2],
                   p[(13*W+22)*4], p[(13*W+22)*4+1], p[(13*W+22)*4+2], W, H);
            printf("box2=border=%d pad=%d nested=%d outside=%d\n",
                   is_rgb(p, W, 10, 5, 0, 0, 255), is_rgb(p, W, 13, 15, 255, 0, 0),
                   is_rgb(p, W, 22, 13, 0, 255, 0), is_rgb(p, W, 2, 5, 255, 255, 255));
        } else printf("box=nil\n");

        // 2) display:flex row: two children side by side (red 40px then green 40px)
        [wv loadHTMLString:@"<html><body bgcolor=\"#ffffff\"><div style=\"display:flex;width:160px;height:20px\">"
            "<div style=\"width:40px;height:20px;background-color:#ff0000\"></div>"
            "<div style=\"width:40px;height:20px;background-color:#00ff00\"></div></div></body></html>" baseURL:nil];
        __block NSImage *img2 = nil;
        [wv takeSnapshotWithConfiguration:sc completionHandler:^(NSImage *i, NSError *e) { img2 = i; }];
        void *cg2 = img2 ? _dwNSImageGetCGImage((__bridge void *)img2) : NULL;
        const unsigned char *p2 = cg2 ? _dwCGImageCopyPixels(cg2, &W, &H) : NULL;
        if (p2) {
            printf("flex=red=%d green=%d white=%d\n",
                   is_rgb(p2, W, 20, 10, 255, 0, 0), is_rgb(p2, W, 60, 10, 0, 255, 0), is_rgb(p2, W, 100, 10, 255, 255, 255));
        } else printf("flex=nil\n");

        // 3) inline spans: red inline background, green inline background side by side,
        //    wrapped onto a second line when exceeding the width; display:none hidden.
        [wv loadHTMLString:@"<html><body bgcolor=\"#ffffff\">"
            "<div style=\"width:60px;height:40px;background-color:#0000ff\">"
            "<span style=\"background-color:#ff0000\">aaaaa</span><span style=\"background-color:#00ff00\">bbbbb</span>"
            "</div>"
            "<div style=\"display:none;width:60px;height:20px;background-color:#ffff00\"></div>"
            "</body></html>" baseURL:nil];
        __block NSImage *img3 = nil;
        [wv takeSnapshotWithConfiguration:sc completionHandler:^(NSImage *i, NSError *e) { img3 = i; }];
        void *cg3 = img3 ? _dwNSImageGetCGImage((__bridge void *)img3) : NULL;
        const unsigned char *p3 = cg3 ? _dwCGImageCopyPixels(cg3, &W, &H) : NULL;
        if (p3) {
            // first span background red at y=0..13 (text bar blue at y=2..9);
            // second span wraps onto the next line (y=14..27) with a green bg;
            // the yellow display:none box after the div is not painted.
            printf("inline=red=%d green=%d text=%d blue=%d wrap=%d none=%d\n",
                   is_rgb(p3, W, 3, 1, 255, 0, 0), is_rgb(p3, W, 3, 15, 0, 255, 0),
                   is_rgb(p3, W, 3, 5, 0, 0, 255), is_rgb(p3, W, 50, 35, 0, 0, 255),
                   is_rgb(p3, W, 3, 15, 0, 255, 0), is_rgb(p3, W, 30, 50, 255, 255, 255));
        } else printf("inline=nil\n");
        printf("CSS2_PROBE_DONE\n");
    }
    return 0;
}
