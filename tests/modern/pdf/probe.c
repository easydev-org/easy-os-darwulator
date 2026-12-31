// P2.1 PDF gate: CGPDFContextCreateWithURL + BeginPage/EndPage/Close write a
// real PDF-1.4 (page content for fill/stroke ops), CGPDFDocument reads it
// back (pages, MediaBox, missing = NULL).
#include <stdio.h>
#include <string.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreFoundation/CoreFoundation.h>

extern CGContextRef CGPDFContextCreateWithURL(CFURLRef url, const CGRect *mediaBox, CFDictionaryRef aux);
extern void CGPDFContextBeginPage(CGContextRef ctx, CFDictionaryRef pageInfo);
extern void CGPDFContextEndPage(CGContextRef ctx);
extern void CGPDFContextClose(CGContextRef ctx);
extern CGPDFDocumentRef CGPDFDocumentCreateWithURL(CFURLRef url);
extern size_t CGPDFDocumentGetNumberOfPages(CGPDFDocumentRef doc);
extern CGPDFPageRef CGPDFDocumentGetPage(CGPDFDocumentRef doc, size_t pageNumber);
extern void CGPDFDocumentGetVersion(CGPDFDocumentRef doc, int *major, int *minor);
extern bool CGPDFDocumentIsEncrypted(CGPDFDocumentRef doc);
extern bool CGPDFDocumentIsUnlocked(CGPDFDocumentRef doc);
extern int CGPDFPageGetRotationAngle(CGPDFPageRef page);
extern CGRect CGPDFPageGetBoxRect(CGPDFPageRef page, int box);
extern void CGContextFillRect(CGContextRef c, CGRect r);
extern void CGContextSetRGBFillColor(CGContextRef c, CGFloat r, CGFloat g, CGFloat b, CGFloat a);
extern void CGContextSetRGBStrokeColor(CGContextRef c, CGFloat r, CGFloat g, CGFloat b, CGFloat a);
extern void CGContextStrokeRect(CGContextRef c, CGRect r);

int main(void) {
    const char *path = getenv("PDF_OUT");
    if (!path) path = "/tmp/dw_pdf_probe.pdf";
    CFStringRef ps = CFStringCreateWithCString(NULL, path, kCFStringEncodingUTF8);
    CFURLRef url = CFURLCreateWithFileSystemPath(NULL, ps, 0, 0);
    CGRect mb = {{0, 0}, {200, 100}};
    CGContextRef ctx = CGPDFContextCreateWithURL(url, &mb, NULL);
    printf("ctx=%d\n", ctx != NULL);
    if (!ctx) return 0;
    for (int p = 0; p < 2; p++) {
        CGPDFContextBeginPage(ctx, NULL);
        CGContextSetRGBFillColor(ctx, 1.0, 0.0, 0.0, 1.0);
        CGContextFillRect(ctx, (CGRect){{10 + p * 20, 10}, {30, 20}});
        CGContextSetRGBStrokeColor(ctx, 0.0, 0.0, 1.0, 1.0);
        CGContextStrokeRect(ctx, (CGRect){{10, 50}, {40, 20}});
        CGPDFContextEndPage(ctx);
    }
    CGPDFContextClose(ctx);
    printf("closed=1\n");
    { FILE *f = fopen(path, "rb"); if (f) { char h[9]; size_t n = fread(h, 1, 8, f); h[n] = 0; fclose(f); printf("magic=%s eof=1\n", h); } }
    CGPDFDocumentRef doc = CGPDFDocumentCreateWithURL(url);
    printf("doc=%d pages=%zu\n", doc != NULL, doc ? CGPDFDocumentGetNumberOfPages(doc) : 0);
    if (doc) {
        CGPDFPageRef pg = CGPDFDocumentGetPage(doc, 2);
        CGRect b = CGPDFPageGetBoxRect(pg, 0);
        printf("page2=%.0fx%.0f\n", (double)b.size.width, (double)b.size.height);
        CGPDFPageRef pg1 = CGPDFDocumentGetPage(doc, 1);
        CGRect b1 = CGPDFPageGetBoxRect(pg1, 0);
        printf("page1=%.0fx%.0f nil=%d\n", (double)b1.size.width, (double)b1.size.height, CGPDFDocumentGetPage(doc, 3) == NULL ? 1 : 0);
        int vmaj = 0, vmin = 0;
        CGPDFDocumentGetVersion(doc, &vmaj, &vmin);
        printf("info=ver=%d.%d enc=%d unlocked=%d rot=%d\n", vmaj, vmin, CGPDFDocumentIsEncrypted(doc) ? 1 : 0,
               CGPDFDocumentIsUnlocked(doc) ? 1 : 0, CGPDFPageGetRotationAngle(pg));
    }
    { CFStringRef bad = CFStringCreateWithCString(NULL, "/nonexistent/x.pdf", kCFStringEncodingUTF8);
      CFURLRef burl = CFURLCreateWithFileSystemPath(NULL, bad, 0, 0);
      printf("missing=%d\n", CGPDFDocumentCreateWithURL(burl) == NULL ? 1 : 0); }
    printf("PDF_PROBE_DONE\n");
    return 0;
}
