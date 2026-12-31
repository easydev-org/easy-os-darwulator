// P2.1 PDFKit gate: PDFDocument / PDFPage backed by the CoreGraphics PDF
// reader — pageCount, major/minor version, MediaBox, drawWithBox:toContext:
// (red fill from the page content stream), thumbnailOfSize:forBox:.
#import <Foundation/Foundation.h>
#import <PDFKit/PDFKit.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <stdlib.h>
extern CGContextRef CGContextCreateWithBitmap(int w, int h);
extern const unsigned char *CGContextGetRasterData(CGContextRef c);
int main(void) {
    @autoreleasepool {
        const char *path = getenv("DW_PDFK_PATH");
        if (!path) path = "dw_pdf_draw_probe.pdf";
        PDFDocument *doc = [[PDFDocument alloc] initWithURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:path]]];
        printf("pdfkit=doc=%d pages=%lu ver=%ld.%ld enc=%d\n", doc != nil, (unsigned long)[doc pageCount],
               (long)[doc majorVersion], (long)[doc minorVersion], [doc isEncrypted] ? 1 : 0);
        PDFPage *pg = [doc pageAtIndex:0];
        NSRect b = [pg boundsForBox:kPDFDisplayBoxMediaBox];
        printf("pdfkit=page=%d box=%.0fx%.0f rot=%ld ref=%d\n", pg != nil, b.size.width, b.size.height,
               (long)[pg rotation], [pg pageRef] != NULL);
        CGContextRef ctx = CGContextCreateWithBitmap(100, 80);
        [pg drawWithBox:kPDFDisplayBoxMediaBox toContext:ctx];
        const unsigned char *px = CGContextGetRasterData(ctx);
        int ix = (20 * 100 + 25) * 4;
        printf("pdfkit=draw=%d,%d,%d\n", px[ix], px[ix+1], px[ix+2]);
        NSImage *th = [pg thumbnailOfSize:NSMakeSize(8, 8) forBox:kPDFDisplayBoxMediaBox];
        printf("pdfkit=thumb=%d size=%.0fx%.0f\n", th != nil, th ? th.size.width : 0, th ? th.size.height : 0);
    }
    return 0;
}
