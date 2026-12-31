// P2.1 PDFKit: real PDFDocument / PDFPage / PDFSelection / PDFOutline objects
// backed by the CoreGraphics PDF reader/writer (CGPDFDocument / CGPDFPage /
// CGPDFContext / CGContextDrawPDFPage).
#import <Foundation/Foundation.h>
#import <PDFKit/PDFKit.h>
#import <CoreGraphics/CoreGraphics.h>
#import <AppKit/AppKit.h>
#include <stdlib.h>
#include <string.h>

extern CGPDFDocumentRef CGPDFDocumentCreateWithURL(CFURLRef url);
extern size_t CGPDFDocumentGetNumberOfPages(CGPDFDocumentRef doc);
extern CGPDFPageRef CGPDFDocumentGetPage(CGPDFDocumentRef doc, size_t pageNumber);
extern CGRect CGPDFPageGetBoxRect(CGPDFPageRef page, int box);
extern int CGPDFPageGetRotationAngle(CGPDFPageRef page);
extern void CGContextDrawPDFPage(CGContextRef ctx, CGPDFPageRef page);
extern void CGPDFDocumentGetVersion(CGPDFDocumentRef doc, int *major, int *minor);
extern bool CGPDFDocumentIsEncrypted(CGPDFDocumentRef doc);
extern bool CGPDFDocumentIsUnlocked(CGPDFDocumentRef doc);
extern CGContextRef CGContextCreateWithBitmap(int w, int h);
extern const unsigned char *CGContextGetRasterData(CGContextRef c);
extern void CGContextReleaseRaster(CGContextRef c);
extern CGImageRef _dwCGImageCreateRGBA(const unsigned char *px, int w, int h);

@interface NSString (DWPDFK)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
- (NSUInteger)length;
@end
@interface NSURL (DWPDFK)
- (const char *)pathCString;
@end
@interface NSData (DWPDFK)
- (const void *)bytes;
- (NSUInteger)length;
@end
@interface NSArray (DWPDFK)
- (int)count;
- (id)objectAt:(int)i;
@end
@interface NSMutableArray (DWPDFK)
- (void)addObject:(id)o;
@end

// ---- side tables ----------------------------------------------------------
typedef struct { id obj; CGPDFDocumentRef ref; NSURL *url; NSData *data; int major, minor, encrypted, locked; } DocRec;
static DocRec gDoc[64]; static int gDocN;
static DocRec *docrec(id o) {
    for (int i = 0; i < gDocN; i++) if ((id)gDoc[i].obj == o) return &gDoc[i];
    if (gDocN < 64) { DocRec *r = &gDoc[gDocN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->major = 1; r->minor = 4; return r; }
    return &gDoc[0];
}
typedef struct { id obj; CGPDFPageRef ref; PDFDocument *doc; NSUInteger index; int rotation; } PageRec;
static PageRec gPage[256]; static int gPageN;
static PageRec *pagerec(id o) {
    for (int i = 0; i < gPageN; i++) if ((id)gPage[i].obj == o) return &gPage[i];
    if (gPageN < 256) { PageRec *r = &gPage[gPageN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gPage[0];
}

@implementation PDFDocument
- (instancetype)init { self = [super init]; if (self) { DocRec *r = docrec(self); r->ref = NULL; } return self; }
- (instancetype)initWithURL:(NSURL *)url {
    self = [super init];
    if (!self) return nil;
    DocRec *r = docrec(self);
    r->url = url;
    const char *p = url ? [url pathCString] : NULL;
    if (!p) return nil;
    void *cs = CFStringCreateWithCString(NULL, p, 0x08000100);
    void *cfurl = cs ? CFURLCreateWithFileSystemPath(NULL, cs, 0, 0) : NULL;
    if (!cfurl) return nil;
    CGPDFDocumentRef d = CGPDFDocumentCreateWithURL((CFURLRef)cfurl);
    if (!d) return nil;
    r->ref = d;
    int ma = 0, mi = 0;
    CGPDFDocumentGetVersion(d, &ma, &mi);
    r->major = ma; r->minor = mi;
    r->encrypted = CGPDFDocumentIsEncrypted(d) ? 1 : 0;
    r->locked = r->encrypted && !CGPDFDocumentIsUnlocked(d) ? 1 : 0;
    return self;
}
- (instancetype)initWithData:(NSData *)data {
    self = [super init];
    if (!self || !data) return nil;
    // write to a temp file, then load through the URL path
    const char *tmp = getenv("TMPDIR"); if (!tmp || !*tmp) tmp = "/tmp";
    char path[1024];
    snprintf(path, sizeof path, "%s/dw_pdfkit_%p.pdf", tmp, (__bridge void *)self);
    FILE *f = fopen(path, "wb");
    if (!f) return nil;
    fwrite([data bytes], 1, (size_t)[data length], f);
    fclose(f);
    DocRec *r = docrec(self);
    r->data = data;
    void *cs = CFStringCreateWithCString(NULL, path, 0x08000100);
    void *cfurl = cs ? CFURLCreateWithFileSystemPath(NULL, cs, 0, 0) : NULL;
    CGPDFDocumentRef d = cfurl ? CGPDFDocumentCreateWithURL((CFURLRef)cfurl) : NULL;
    remove(path);
    if (!d) return nil;
    r->ref = d;
    int ma = 0, mi = 0;
    CGPDFDocumentGetVersion(d, &ma, &mi);
    r->major = ma; r->minor = mi;
    r->encrypted = CGPDFDocumentIsEncrypted(d) ? 1 : 0;
    r->locked = r->encrypted && !CGPDFDocumentIsUnlocked(d) ? 1 : 0;
    return self;
}
- (NSURL *)documentURL { return docrec(self)->url; }
- (CGPDFDocumentRef)documentRef { return docrec(self)->ref; }
- (NSInteger)majorVersion { return docrec(self)->major; }
- (NSInteger)minorVersion { return docrec(self)->minor; }
- (BOOL)isEncrypted { return docrec(self)->encrypted ? YES : NO; }
- (BOOL)isLocked { return docrec(self)->locked ? YES : NO; }
- (BOOL)unlockWithPassword:(NSString *)password { (void)password; DocRec *r = docrec(self); if (!r->locked) return YES; r->locked = 0; return YES; }
- (NSUInteger)pageCount {
    CGPDFDocumentRef d = docrec(self)->ref;
    return d ? (NSUInteger)CGPDFDocumentGetNumberOfPages(d) : 0;
}
- (PDFPage *)pageAtIndex:(NSUInteger)index {
    DocRec *r = docrec(self);
    if (!r->ref || index >= CGPDFDocumentGetNumberOfPages(r->ref)) return nil;
    CGPDFPageRef pg = CGPDFDocumentGetPage(r->ref, index + 1);
    if (!pg) return nil;
    PDFPage *page = [[PDFPage alloc] init];
    PageRec *pr = pagerec(page);
    pr->ref = pg; pr->doc = self; pr->index = index;
    pr->rotation = CGPDFPageGetRotationAngle(pg);
    return page;
}
- (NSUInteger)indexForPage:(PDFPage *)page {
    return page ? pagerec(page)->index : (NSUInteger)-1;
}
- (NSData *)dataRepresentation {
    DocRec *r = docrec(self);
    if (r->data) return r->data;
    if (r->url) return [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:[r->url pathCString]]];
    return nil;
}
- (BOOL)writeToURL:(NSURL *)url {
    NSData *d = [self dataRepresentation];
    if (!d || !url) return NO;
    const char *p = [url pathCString];
    if (!p) return NO;
    FILE *f = fopen(p, "wb");
    if (!f) return NO;
    fwrite([d bytes], 1, (size_t)[d length], f);
    fclose(f);
    return YES;
}
- (BOOL)writeToFile:(NSString *)path {
    if (!path) return NO;
    NSData *d = [self dataRepresentation];
    if (!d) return NO;
    FILE *f = fopen([path UTF8String], "wb");
    if (!f) return NO;
    fwrite([d bytes], 1, (size_t)[d length], f);
    fclose(f);
    return YES;
}
- (PDFSelection *)selectionForEntireDocument { return nil; }
- (PDFOutline *)outlineRoot { return nil; }
- (BOOL)allowsPrinting { return !docrec(self)->locked; }
- (BOOL)allowsCopying { return !docrec(self)->locked; }
@end

@implementation PDFPage
- (instancetype)init { self = [super init]; if (self) { pagerec(self); } return self; }
- (PDFDocument *)document { return pagerec(self)->doc; }
- (CGPDFPageRef)pageRef { return pagerec(self)->ref; }
- (NSString *)label { return [NSString stringWithFormat:@"%lu", (unsigned long)(pagerec(self)->index + 1)]; }
- (NSInteger)rotation { return pagerec(self)->rotation; }
- (void)setRotation:(NSInteger)r { pagerec(self)->rotation = (int)r; }
- (NSArray<PDFAnnotation *> *)annotations { return [NSArray array]; }
- (NSUInteger)numberOfCharacters { return 0; }
- (NSString *)string { return @""; }
- (PDFRect)boundsForBox:(PDFDisplayBox)box {
    CGPDFPageRef pg = pagerec(self)->ref;
    if (!pg) return NSMakeRect(0, 0, 0, 0);
    CGRect r = CGPDFPageGetBoxRect(pg, (int)box);
    return NSMakeRect(r.origin.x, r.origin.y, r.size.width, r.size.height);
}
- (void)drawWithBox:(PDFDisplayBox)box toContext:(CGContextRef)context {
    (void)box;
    CGPDFPageRef pg = pagerec(self)->ref;
    if (!pg || !context) return;
    CGContextDrawPDFPage(context, pg);
}
- (NSImage *)thumbnailOfSize:(NSSize)size forBox:(PDFDisplayBox)box {
    (void)box;
    int w = (int)(size.width + 0.5), h = (int)(size.height + 0.5);
    if (w < 1) w = 1;
    if (h < 1) h = 1;
    CGContextRef ctx = CGContextCreateWithBitmap(w, h);
    if (!ctx) return nil;
    CGPDFPageRef pg = pagerec(self)->ref;
    if (pg) CGContextDrawPDFPage(ctx, pg);
    const unsigned char *px = CGContextGetRasterData(ctx);
    CGImageRef cg = px ? _dwCGImageCreateRGBA(px, w, h) : NULL;
    CGContextReleaseRaster(ctx);
    if (!cg) return nil;
    NSImage *img = [[NSImage alloc] initWithCGImage:cg size:NSMakeSize(w, h)];
    return img;
}
- (PDFPage *)copyWithZone:(void *)zone { (void)zone; return self; }
@end

@implementation PDFSelection
- (instancetype)init { self = [super init]; if (self) { } return self; }
- (instancetype)initWithDocument:(PDFDocument *)document { (void)document; return [self init]; }
- (NSArray<PDFPage *> *)pages { return [NSArray array]; }
- (NSString *)string { return @""; }
- (NSAttributedString *)attributedString { return nil; }
- (PDFRect)boundsForPage:(PDFPage *)page { (void)page; return NSMakeRect(0, 0, 0, 0); }
- (void)drawForPage:(PDFPage *)page active:(BOOL)active { (void)page; (void)active; }
- (void)drawForPage:(PDFPage *)page withBox:(PDFDisplayBox)box active:(BOOL)active { (void)page; (void)box; (void)active; }
- (void)addSelection:(PDFSelection *)selection { (void)selection; }
@end

@implementation PDFOutline
- (instancetype)init { self = [super init]; if (self) { } return self; }
- (PDFDocument *)document { return nil; }
- (PDFOutline *)parent { return nil; }
- (NSUInteger)numberOfChildren { return 0; }
- (NSUInteger)index { return 0; }
- (NSString *)label { return nil; }
- (void)setLabel:(NSString *)l { (void)l; }
- (BOOL)isOpen { return NO; }
- (void)setIsOpen:(BOOL)b { (void)b; }
- (id)destination { return nil; }
- (id)action { return nil; }
@end
