// P3.6 CoreImage: real RGBA8 pixel pipeline for a useful filter subset.
//
//   CIImage  : raw RGBA8 buffer + extent; imageWithCGImage: reads the
//              CGImage's `pixels` array via `_dwCGImageCopyPixels` (a helper
//              exported by CoreGraphics), imageWithColor:, emptyImage,
//              imageByCroppingToRect:, imageByApplyingTransform:,
//              imageByCompositingOverImage:, imageByApplyingFilter:.
//   CIFilter : filterWithName: for CIColorMatrix, CIColorControls,
//              CIGaussianBlur, CISourceOverCompositing; setValue:forKey: /
//              valueForKey: / outputImage.
//   CIContext: createCGImage:fromRect: returns a CGImage built from the
//              filtered pixels (via `_dwCGImageMakeRGBA`), plus PNG
//              representation.
//   CIColor / CIVector: value holders.
//
// The helper functions `_dwCGImageGetPixels` / `_dwCGImageCreateWithRGBA` are
// defined in CoreGraphics (Swift) and exported with @_cdecl so we can move
// pixels between CGImage and CIImage without knowing CoreGraphics internals.
#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdio.h>

@interface NSString (DWCi)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
@end
@interface NSNumber (DWCi)
- (double)doubleValue;
- (float)floatValue;
- (long long)longLongValue;
@end
@interface NSArray (DWCi)
- (int)count;
- (id)objectAt:(int)i;
- (id)firstObject;
@end
@interface NSDictionary (DWCi)
- (id)objectForKey:(id)k;
- (void)setObject:(id)o forKey:(id)k;
@end
@interface NSMutableArray (DWCi)
- (void)addObject:(id)o;
@end
@interface NSMutableDictionary (DWCi)
- (void)setObject:(id)o forKey:(id)k;
@end

// CoreGraphics helpers (Swift @_cdecl side).
extern const unsigned char *_dwCGImageCopyPixels(void *cgimage, int *outW, int *outH);
extern void *_dwCGImageCreateRGBA(const unsigned char *pixels, int w, int h);

static double cg_clamp01(double v);
// ---- pixel struct ---------------------------------------------------------
typedef struct {
    int w, h;
    unsigned char *px;    // w*h*4 RGBA (top-left origin)
    int owned;
} CIPix;

// ---- CIVector / CIColor ---------------------------------------------------
typedef struct { id obj; double vals[4]; int n; } CIVecRec;
static CIVecRec gVec[256]; static int gVecN;
static CIVecRec *vecrec(id o) {
    for (int i = 0; i < gVecN; i++) if ((id)gVec[i].obj == o) return &gVec[i];
    if (gVecN < 256) { CIVecRec *r = &gVec[gVecN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gVec[0];
}
@implementation CIVector
+ (instancetype)vectorWithX:(double)x Y:(double)y Z:(double)z W:(double)w {
    CIVector *v = [[self alloc] init];
    CIVecRec *r = vecrec(v); r->vals[0] = x; r->vals[1] = y; r->vals[2] = z; r->vals[3] = w; r->n = 4;
    return v;
}
+ (instancetype)vectorWithX:(double)x Y:(double)y Z:(double)z {
    CIVector *v = [[self alloc] init];
    CIVecRec *r = vecrec(v); r->vals[0] = x; r->vals[1] = y; r->vals[2] = z; r->vals[3] = 0; r->n = 3;
    return v;
}
+ (instancetype)vectorWithX:(double)x Y:(double)y {
    CIVector *v = [[self alloc] init];
    CIVecRec *r = vecrec(v); r->vals[0] = x; r->vals[1] = y; r->n = 2;
    return v;
}
+ (instancetype)vectorWithX:(double)x {
    CIVector *v = [[self alloc] init];
    CIVecRec *r = vecrec(v); r->vals[0] = x; r->n = 1;
    return v;
}
- (double)valueAtIndex:(NSUInteger)i { CIVecRec *r = vecrec(self); return (int)i < r->n ? r->vals[i] : 0; }
- (NSUInteger)count { return (NSUInteger)vecrec(self)->n; }
@end

@implementation CIColor
+ (instancetype)colorWithRed:(double)r green:(double)g blue:(double)b alpha:(double)a {
    CIColor *c = [[self alloc] init];
    CIVecRec *rec = vecrec(c); rec->vals[0] = r; rec->vals[1] = g; rec->vals[2] = b; rec->vals[3] = a; rec->n = 4;
    return c;
}
+ (instancetype)colorWithRed:(double)r green:(double)g blue:(double)b {
    return [self colorWithRed:r green:g blue:b alpha:1.0];
}
- (double)red { return vecrec(self)->vals[0]; }
- (double)green { return vecrec(self)->vals[1]; }
- (double)blue { return vecrec(self)->vals[2]; }
- (double)alpha { return vecrec(self)->vals[3]; }
@end

// ---- CIImage ---------------------------------------------------------------
typedef struct { id obj; CIPix pix; } CIImgRec;
static CIImgRec gImg[256]; static int gImgN;
static CIImgRec *imgrec(id o) {
    for (int i = 0; i < gImgN; i++) if ((id)gImg[i].obj == o) return &gImg[i];
    if (gImgN < 256) { CIImgRec *r = &gImg[gImgN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gImg[0];
}
static CIPix cipix_copy(CIPix p) {
    CIPix q; q.w = p.w; q.h = p.h; q.owned = 1; q.px = (unsigned char *)malloc((size_t)p.w * p.h * 4);
    if (q.px && p.px) memcpy(q.px, p.px, (size_t)p.w * p.h * 4);
    return q;
}
static CIPix cipix_empty(int w, int h) {
    CIPix q; q.w = w > 0 ? w : 1; q.h = h > 0 ? h : 1; q.owned = 1;
    q.px = (unsigned char *)calloc((size_t)q.w * q.h * 4, 1);
    return q;
}

@implementation CIImage
- (instancetype)init { self = [super init]; if (self) imgrec(self)->pix = cipix_empty(1, 1); return self; }
- (instancetype)initWithCGImage:(void *)cgImage {
    self = [super init];
    if (self) {
        CIImgRec *r = imgrec(self);
        int w = 0, h = 0;
        const unsigned char *px = cgImage ? _dwCGImageCopyPixels(cgImage, &w, &h) : NULL;
        if (px && w > 0 && h > 0) {
            r->pix.w = w; r->pix.h = h; r->pix.owned = 1;
            r->pix.px = (unsigned char *)malloc((size_t)w * h * 4);
            memcpy(r->pix.px, px, (size_t)w * h * 4);
        } else { r->pix = cipix_empty(1, 1); }
    }
    return self;
}
- (instancetype)initWithColor:(CIColor *)color {
    self = [super init];
    if (self) {
        CIImgRec *r = imgrec(self);
        r->pix = cipix_empty(1, 1);
        CIVecRec *c = vecrec(color);
        double a = (c->n >= 4) ? c->vals[3] : 1.0;
        r->pix.px[0] = (unsigned char)(c->vals[0] * 255.0 * a + 0.5);
        r->pix.px[1] = (unsigned char)(c->vals[1] * 255.0 * a + 0.5);
        r->pix.px[2] = (unsigned char)(c->vals[2] * 255.0 * a + 0.5);
        r->pix.px[3] = (unsigned char)(a * 255.0 + 0.5);
    }
    return self;
}
- (CIImage *)imageByApplyingOrientation:(int)orientation {
    // 1 = up, 2 = up-mirrored, 3 = down, 4 = down-mirrored, 5 = left-mirrored,
    // 6 = right, 7 = right-mirrored, 8 = left (EXIF orientation).
    CIImgRec *r = imgrec(self);
    int w = r->pix.w, h = r->pix.h;
    int nw = (orientation >= 5) ? h : w;
    int nh = (orientation >= 5) ? w : h;
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_empty(nw, nh);
    for (int y = 0; y < nh; y++) for (int x = 0; x < nw; x++) {
        int sx = x, sy = y;
        switch (orientation) {
        case 2: sx = w - 1 - x; sy = y; break;
        case 3: sx = w - 1 - x; sy = h - 1 - y; break;
        case 4: sx = x; sy = h - 1 - y; break;
        case 5: sx = y; sy = x; break;
        case 6: sx = y; sy = h - 1 - x; break;
        case 7: sx = w - 1 - y; sy = h - 1 - x; break;
        case 8: sx = w - 1 - y; sy = x; break;
        default: break;
        }
        if (sx < 0 || sx >= w || sy < 0 || sy >= h) continue;
        memcpy(o->pix.px + ((size_t)y * nw + x) * 4, r->pix.px + ((size_t)sy * w + sx) * 4, 4);
    }
    return out;
}
- (CGAffineTransform)imageTransformForOrientation:(int)orientation {
    switch (orientation) {
    case 2: return CGAffineTransformMake(-1, 0, 0, 1, 0, 0);
    case 3: return CGAffineTransformMake(-1, 0, 0, -1, 0, 0);
    case 4: return CGAffineTransformMake(1, 0, 0, -1, 0, 0);
    case 5: return CGAffineTransformMake(0, 1, 1, 0, 0, 0);
    case 6: return CGAffineTransformMake(0, 1, -1, 0, 0, 0);
    case 7: return CGAffineTransformMake(0, -1, -1, 0, 0, 0);
    case 8: return CGAffineTransformMake(0, -1, 1, 0, 0, 0);
    default: { CGAffineTransform t = { 1, 0, 0, 1, 0, 0 }; return t; }
    }
}
- (CIImage *)imageByClampingToExtent {
    CIImgRec *r = imgrec(self);
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_copy(r->pix);
    return out;
}
- (CIImage *)imageByClampingToRect:(CGRect)rect { (void)rect; return [self imageByClampingToExtent]; }
- (CIImage *)imageByPremultiplyingAlpha {
    CIImgRec *r = imgrec(self);
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_copy(r->pix);
    for (int i = 0; i < o->pix.w * o->pix.h; i++) {
        unsigned char *p = o->pix.px + (size_t)i * 4;
        double a = p[3] / 255.0;
        p[0] = (unsigned char)(p[0] * a + 0.5);
        p[1] = (unsigned char)(p[1] * a + 0.5);
        p[2] = (unsigned char)(p[2] * a + 0.5);
    }
    return out;
}
- (CIImage *)imageByUnpremultiplyingAlpha {
    CIImgRec *r = imgrec(self);
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_copy(r->pix);
    for (int i = 0; i < o->pix.w * o->pix.h; i++) {
        unsigned char *p = o->pix.px + (size_t)i * 4;
        double a = p[3] / 255.0;
        if (a > 1e-6) {
            p[0] = (unsigned char)(cg_clamp01(p[0] / 255.0 / a) * 255.0 + 0.5);
            p[1] = (unsigned char)(cg_clamp01(p[1] / 255.0 / a) * 255.0 + 0.5);
            p[2] = (unsigned char)(cg_clamp01(p[2] / 255.0 / a) * 255.0 + 0.5);
        }
    }
    return out;
}
- (CIImage *)imageBySettingAlphaOneInExtent:(CGRect)extent {
    CIImgRec *r = imgrec(self);
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_copy(r->pix);
    int x0 = (int)extent.origin.x, y0 = (int)extent.origin.y;
    int x1 = (int)(extent.origin.x + extent.size.width), y1 = (int)(extent.origin.y + extent.size.height);
    for (int y = y0; y < y1 && y < o->pix.h; y++) for (int x = x0; x < x1 && x < o->pix.w; x++) {
        if (x < 0 || y < 0) continue;
        o->pix.px[((size_t)y * o->pix.w + x) * 4 + 3] = 255;
    }
    return out;
}
- (CIImage *)imageByApplyingGaussianBlurWithSigma:(double)sigma {
    CIFilter *f = [CIFilter filterWithName:@"CIGaussianBlur"];
    if (!f) return self;
    [f setValue:self forKey:@"inputImage"];
    [f setValue:@(sigma * 2.0) forKey:@"inputRadius"];
    return [f outputImage] ?: self;
}
- (CIImage *)imageBySettingProperties:(NSDictionary *)properties { (void)properties; return self; }
- (CIImage *)imageBySamplingLinear { return self; }
- (CIImage *)imageBySamplingNearest { return self; }
- (CIImage *)imageByInsertingIntermediate { return self; }
- (CIImage *)imageByInsertingIntermediate:(BOOL)cache { (void)cache; return self; }
+ (instancetype)imageWithContentsOfURL:(NSURL *)url {
    if (!url) return nil;
    const char *p = NULL;
    NSString *ps = [url path];
    if (ps) p = [ps UTF8String];
    if (!p) return nil;
    // decode through ImageIO's CGImageSource + CGImage → CIImage
    void *src = CGImageSourceCreateWithURL((__bridge void *)url, NULL);
    if (!src) return nil;
    void *cg = CGImageSourceCreateImageAtIndex(src, 0, NULL);
    if (!cg) return nil;
    int w = 0, h = 0;
    const unsigned char *px = _dwCGImageCopyPixels(cg, &w, &h);
    if (!px || w <= 0 || h <= 0) return nil;
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix.w = w; o->pix.h = h; o->pix.owned = 1;
    o->pix.px = (unsigned char *)malloc((size_t)w * h * 4);
    memcpy(o->pix.px, px, (size_t)w * h * 4);
    return out;
}
+ (instancetype)imageWithData:(NSData *)data {
    if (!data || data.length == 0) return nil;
    const char *tmp = getenv("TMPDIR"); if (!tmp || !*tmp) tmp = "/tmp";
    char path[512];
    snprintf(path, sizeof path, "%s/dw_ci_data_%p.bin", tmp, (__bridge void *)data);
    FILE *f = fopen(path, "wb");
    if (!f) return nil;
    fwrite([data bytes], 1, (size_t)data.length, f);
    fclose(f);
    CIImage *out = [self imageWithContentsOfURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:path]]];
    remove(path);
    return out;
}
+ (instancetype)emptyImage { CIImage *i = [[self alloc] init]; return i; }
+ (instancetype)imageWithCGImage:(void *)cgImage {
    CIImage *i = [[self alloc] init];
    CIImgRec *r = imgrec(i);
    int w = 0, h = 0;
    const unsigned char *px = cgImage ? _dwCGImageCopyPixels(cgImage, &w, &h) : NULL;
    if (px && w > 0 && h > 0) {
        r->pix.w = w; r->pix.h = h; r->pix.owned = 1;
        r->pix.px = (unsigned char *)malloc((size_t)w * h * 4);
        memcpy(r->pix.px, px, (size_t)w * h * 4);
    } else {
        r->pix = cipix_empty(1, 1);
    }
    return i;
}
+ (instancetype)imageWithColor:(CIColor *)color {
    CIImage *i = [[self alloc] init];
    CIImgRec *r = imgrec(i);
    r->pix = cipix_empty(1, 1);
    CIVecRec *c = vecrec(color);
    double a = (c->n >= 4) ? c->vals[3] : 1.0;
    r->pix.px[0] = (unsigned char)(c->vals[0] * 255.0 * a + 0.5);
    r->pix.px[1] = (unsigned char)(c->vals[1] * 255.0 * a + 0.5);
    r->pix.px[2] = (unsigned char)(c->vals[2] * 255.0 * a + 0.5);
    r->pix.px[3] = (unsigned char)(a * 255.0 + 0.5);
    return i;
}
- (CGRect)extent { CIImgRec *r = imgrec(self); return CGRectMake(0, 0, r->pix.w, r->pix.h); }
- (BOOL)isOpaque { return YES; }
- (CIImage *)imageByCroppingToRect:(CGRect)rect {
    CIImgRec *r = imgrec(self);
    int x0 = (int)rect.origin.x, y0 = (int)rect.origin.y;
    int cw = (int)rect.size.width, ch = (int)rect.size.height;
    if (cw < 1) cw = 1; if (ch < 1) ch = 1;
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_empty(cw, ch);
    for (int y = 0; y < ch; y++) {
        int sy = y0 + y;
        if (sy < 0 || sy >= r->pix.h) continue;
        for (int x = 0; x < cw; x++) {
            int sx = x0 + x;
            if (sx < 0 || sx >= r->pix.w) continue;
            memcpy(o->pix.px + ((size_t)y * cw + x) * 4, r->pix.px + ((size_t)sy * r->pix.w + sx) * 4, 4);
        }
    }
    return out;
}
- (CIImage *)imageByApplyingTransform:(CGAffineTransform)t {
    CIImgRec *r = imgrec(self);
    int nw = (int)ceilf(fabsf(t.a) * r->pix.w + fabsf(t.c) * r->pix.h);
    int nh = (int)ceilf(fabsf(t.b) * r->pix.w + fabsf(t.d) * r->pix.h);
    if (nw < 1) nw = 1; if (nh < 1) nh = 1;
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_empty(nw, nh);
    double det = t.a * t.d - t.b * t.c;
    if (fabs(det) < 1e-9) return out;
    for (int y = 0; y < nh; y++) {
        for (int x = 0; x < nw; x++) {
            // inverse transform (no translation for the simple affine case)
            double sx = ( t.d * x - t.c * y) / det - t.tx;
            double sy = (-t.b * x + t.a * y) / det - t.ty;
            int ix = (int)floor(sx + 0.5), iy = (int)floor(sy + 0.5);
            if (ix < 0 || ix >= r->pix.w || iy < 0 || iy >= r->pix.h) continue;
            memcpy(o->pix.px + ((size_t)y * nw + x) * 4, r->pix.px + ((size_t)iy * r->pix.w + ix) * 4, 4);
        }
    }
    return out;
}
- (CIImage *)imageByCompositingOverImage:(CIImage *)dest {
    CIImgRec *s = imgrec(self), *d = imgrec(dest);
    int w = s->pix.w > d->pix.w ? s->pix.w : d->pix.w;
    int h = s->pix.h > d->pix.h ? s->pix.h : d->pix.h;
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    o->pix = cipix_empty(w, h);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        double sr = 0, sg = 0, sb = 0, sa = 0, dr = 0, dg = 0, db = 0, da = 0;
        if (x < s->pix.w && y < s->pix.h) {
            const unsigned char *p = s->pix.px + ((size_t)y * s->pix.w + x) * 4;
            sr = p[0] / 255.0; sg = p[1] / 255.0; sb = p[2] / 255.0; sa = p[3] / 255.0;
        }
        if (x < d->pix.w && y < d->pix.h) {
            const unsigned char *p = d->pix.px + ((size_t)y * d->pix.w + x) * 4;
            dr = p[0] / 255.0; dg = p[1] / 255.0; db = p[2] / 255.0; da = p[3] / 255.0;
        }
        double oa = sa + da * (1.0 - sa);
        double orr, og, ob;
        if (oa > 1e-9) {
            orr = (sr * sa + dr * da * (1.0 - sa)) / oa;
            og = (sg * sa + dg * da * (1.0 - sa)) / oa;
            ob = (sb * sa + db * da * (1.0 - sa)) / oa;
        } else { orr = og = ob = 0; oa = 0; }
        unsigned char *q = o->pix.px + ((size_t)y * w + x) * 4;
        q[0] = (unsigned char)(orr * 255.0 + 0.5);
        q[1] = (unsigned char)(og * 255.0 + 0.5);
        q[2] = (unsigned char)(ob * 255.0 + 0.5);
        q[3] = (unsigned char)(oa * 255.0 + 0.5);
    }
    return out;
}
- (CIImage *)imageByApplyingFilter:(NSString *)filterName {
    return [self imageByApplyingFilter:filterName withInputParameters:nil];
}
- (CIImage *)imageByApplyingFilter:(NSString *)filterName withInputParameters:(NSDictionary<NSString *, id> *)params {
    CIImage *out = nil;
    CIFilter *f = [CIFilter filterWithName:filterName];
    if (!f) return nil;
    [f setValue:self forKey:kCIInputImageKey];
    if (params) {
        for (NSString *k in params) [f setValue:[params objectForKey:k] forKey:k];
    }
    out = [f outputImage];
    return out;
}
@end

// ---- CIFilter --------------------------------------------------------------
typedef struct {
    id obj;
    NSString *name;
    CIImage *input;
    CIImage *background;
    double mr, mg, mb, ma;
    double br, bg, bb, ba;
    double bias[4];
    double brightness, contrast, saturation;
    double blurRadius;
    double intensity, ev, angle, levels;
    double monoR, monoG, monoB;
} CIFRec;
static CIFRec gFilt[128]; static int gFiltN;
static CIFRec *filrec(id o) {
    for (int i = 0; i < gFiltN; i++) if ((id)gFilt[i].obj == o) return &gFilt[i];
    if (gFiltN < 128) { CIFRec *r = &gFilt[gFiltN++]; memset(r, 0, sizeof(*r)); r->obj = o;
        r->mr = r->mg = r->mb = r->ma = 1; r->saturation = 1; r->contrast = 1; r->intensity = 1; r->levels = 6; r->monoR = 0.6; r->monoG = 0.45; r->monoB = 0.75; return r; }
    return &gFilt[0];
}
static double cg_clamp01(double v) { return v < 0 ? 0 : (v > 1 ? 1 : v); }
static double vec_comp(id v, int idx, double def) {
    if (!v) return def;
    if ([v isKindOfClass:[NSNumber class]]) return [(NSNumber *)v doubleValue];
    CIVecRec *r = vecrec(v);
    return idx < r->n ? r->vals[idx] : 0;
}
static CIPix ci_color_matrix(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    double m[4][5] = {
        { f->mr, 0, 0, 0, f->bias[0] },
        { 0, f->mg, 0, 0, f->bias[1] },
        { 0, 0, f->mb, 0, f->bias[2] },
        { 0, 0, 0, f->ma, f->bias[3] },
    };
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        double r = p[0] / 255.0, g = p[1] / 255.0, b = p[2] / 255.0, a = p[3] / 255.0;
        double nr = m[0][0] * r + m[0][1] * g + m[0][2] * b + m[0][3] * a + m[0][4];
        double ng = m[1][0] * r + m[1][1] * g + m[1][2] * b + m[1][3] * a + m[1][4];
        double nb = m[2][0] * r + m[2][1] * g + m[2][2] * b + m[2][3] * a + m[2][4];
        double na = m[3][0] * r + m[3][1] * g + m[3][2] * b + m[3][3] * a + m[3][4];
        p[0] = (unsigned char)(cg_clamp01(nr) * 255.0 + 0.5);
        p[1] = (unsigned char)(cg_clamp01(ng) * 255.0 + 0.5);
        p[2] = (unsigned char)(cg_clamp01(nb) * 255.0 + 0.5);
        p[3] = (unsigned char)(cg_clamp01(na) * 255.0 + 0.5);
    }
    return out;
}
static CIPix ci_color_controls(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        double r = p[0] / 255.0, g = p[1] / 255.0, b = p[2] / 255.0;
        r = (r - 0.5) * f->contrast + 0.5 + f->brightness;
        g = (g - 0.5) * f->contrast + 0.5 + f->brightness;
        b = (b - 0.5) * f->contrast + 0.5 + f->brightness;
        double lum = 0.299 * r + 0.587 * g + 0.114 * b;
        r = lum + (r - lum) * f->saturation;
        g = lum + (g - lum) * f->saturation;
        b = lum + (b - lum) * f->saturation;
        p[0] = (unsigned char)(cg_clamp01(r) * 255.0 + 0.5);
        p[1] = (unsigned char)(cg_clamp01(g) * 255.0 + 0.5);
        p[2] = (unsigned char)(cg_clamp01(b) * 255.0 + 0.5);
    }
    return out;
}
static CIPix ci_gaussian_blur(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    int R = (int)f->blurRadius;
    if (R < 0) R = 0;
    CIPix out = cipix_copy(in->pix);
    if (R == 0) return out;
    if (R > 32) R = 32;
    int W = in->pix.w, H = in->pix.h;
    double sigma = R > 0 ? (double)R / 2.0 : 0.5;
    double *kern = (double *)malloc(sizeof(double) * (2 * R + 1));
    double sum = 0;
    for (int i = -R; i <= R; i++) { double v = exp(-(double)(i * i) / (2.0 * sigma * sigma)); kern[i + R] = v; sum += v; }
    for (int i = 0; i < 2 * R + 1; i++) kern[i] /= sum;
    unsigned char *tmp = (unsigned char *)malloc((size_t)W * H * 4);
    memset(tmp, 0, (size_t)W * H * 4);
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
        for (int c = 0; c < 4; c++) {
            double s = 0;
            for (int k = -R; k <= R; k++) {
                int sx = x + k; if (sx < 0) sx = 0; if (sx >= W) sx = W - 1;
                s += kern[k + R] * (in->pix.px + ((size_t)y * W + sx) * 4)[c];
            }
            tmp[((size_t)y * W + x) * 4 + c] = (unsigned char)(s + 0.5);
        }
    }
    for (int y = 0; y < H; y++) for (int x = 0; x < W; x++) {
        for (int c = 0; c < 4; c++) {
            double s = 0;
            for (int k = -R; k <= R; k++) {
                int sy = y + k; if (sy < 0) sy = 0; if (sy >= H) sy = H - 1;
                s += kern[k + R] * tmp[((size_t)sy * W + x) * 4 + c];
            }
            out.px[((size_t)y * W + x) * 4 + c] = (unsigned char)(s + 0.5);
        }
    }
    free(tmp); free(kern);
    return out;
}

static CIPix ci_sepia(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    double t = cg_clamp01(f->intensity);
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        double r = p[0] / 255.0, g = p[1] / 255.0, b = p[2] / 255.0;
        double sr = 0.393 * r + 0.769 * g + 0.189 * b;
        double sg = 0.349 * r + 0.686 * g + 0.168 * b;
        double sb = 0.272 * r + 0.534 * g + 0.131 * b;
        p[0] = (unsigned char)(cg_clamp01(r + (sr - r) * t) * 255.0 + 0.5);
        p[1] = (unsigned char)(cg_clamp01(g + (sg - g) * t) * 255.0 + 0.5);
        p[2] = (unsigned char)(cg_clamp01(b + (sb - b) * t) * 255.0 + 0.5);
    }
    return out;
}
static CIPix ci_invert(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        p[0] = 255 - p[0]; p[1] = 255 - p[1]; p[2] = 255 - p[2];
    }
    return out;
}
static CIPix ci_exposure(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    double gain = pow(2.0, f->ev);
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        p[0] = (unsigned char)(cg_clamp01(p[0] / 255.0 * gain) * 255.0 + 0.5);
        p[1] = (unsigned char)(cg_clamp01(p[1] / 255.0 * gain) * 255.0 + 0.5);
        p[2] = (unsigned char)(cg_clamp01(p[2] / 255.0 * gain) * 255.0 + 0.5);
    }
    return out;
}
static CIPix ci_hue(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    double a = f->angle;
    double c = cos(a), s = sin(a);
    double m[3][3] = {
        { 0.299 + 0.701 * c + 0.168 * s, 0.587 - 0.587 * c + 0.330 * s, 0.114 - 0.114 * c - 0.497 * s },
        { 0.299 - 0.299 * c - 0.328 * s, 0.587 + 0.413 * c + 0.035 * s, 0.114 - 0.114 * c + 0.292 * s },
        { 0.299 - 0.300 * c + 1.250 * s, 0.587 - 0.588 * c - 1.050 * s, 0.114 + 0.886 * c - 0.203 * s },
    };
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        double r = p[0] / 255.0, g = p[1] / 255.0, b = p[2] / 255.0;
        p[0] = (unsigned char)(cg_clamp01(m[0][0] * r + m[0][1] * g + m[0][2] * b) * 255.0 + 0.5);
        p[1] = (unsigned char)(cg_clamp01(m[1][0] * r + m[1][1] * g + m[1][2] * b) * 255.0 + 0.5);
        p[2] = (unsigned char)(cg_clamp01(m[2][0] * r + m[2][1] * g + m[2][2] * b) * 255.0 + 0.5);
    }
    return out;
}
static CIPix ci_posterize(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    double n = f->levels < 2 ? 2 : f->levels;
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        for (int ch = 0; ch < 3; ch++) {
            double v = p[ch] / 255.0;
            double q = floor(v * n) / (n - 1.0);
            p[ch] = (unsigned char)(cg_clamp01(q) * 255.0 + 0.5);
        }
    }
    return out;
}
static CIPix ci_monochrome(const CIFRec *f) {
    CIImgRec *in = imgrec(f->input);
    CIPix out = cipix_copy(in->pix);
    double t = cg_clamp01(f->intensity);
    for (int i = 0; i < out.w * out.h; i++) {
        unsigned char *p = out.px + (size_t)i * 4;
        double r = p[0] / 255.0, g = p[1] / 255.0, b = p[2] / 255.0;
        double lum = 0.2126 * r + 0.7152 * g + 0.0722 * b;
        p[0] = (unsigned char)(cg_clamp01(r + (lum * f->monoR * 2.0 - r) * t) * 255.0 + 0.5);
        p[1] = (unsigned char)(cg_clamp01(g + (lum * f->monoG * 2.0 - g) * t) * 255.0 + 0.5);
        p[2] = (unsigned char)(cg_clamp01(b + (lum * f->monoB * 2.0 - b) * t) * 255.0 + 0.5);
    }
    return out;
}

static NSString *kInputImageKey = @"inputImage";
static NSString *kBackgroundImageKey = @"backgroundImage";
static NSString *kRVector = @"inputRVector";
static NSString *kGVector = @"inputGVector";
static NSString *kBVector = @"inputBVector";
static NSString *kAVector = @"inputAVector";
static NSString *kBiasVector = @"inputBiasVector";
static NSString *kBrightness = @"inputBrightness";
static NSString *kContrast = @"inputContrast";
static NSString *kSaturation = @"inputSaturation";
static NSString *kRadius = @"inputRadius";
static NSString *kIntensity = @"inputIntensity";
static NSString *kEV = @"inputEV";
static NSString *kAngle = @"inputAngle";
static NSString *kLevels = @"inputLevels";
static NSString *kMonoColor = @"inputColor";

@implementation CIFilter
+ (instancetype)filterWithName:(NSString *)name {
    if (!name) return nil;
    const char *n = [name UTF8String];
    if (!n) return nil;
    const char *supported[] = { "CIColorMatrix", "CIColorControls", "CIGaussianBlur", "CISourceOverCompositing", "CISourceInCompositing", "CISourceAtopCompositing", "CIPhotoEffectMono", "CIPhotoEffectNoir",
        "CISepiaTone", "CIColorInvert", "CIExposureAdjust", "CIHueAdjust", "CIColorPosterize", "CIColorMonochrome", nil };
    int ok = 0;
    for (int i = 0; supported[i]; i++) if (strcmp(n, supported[i]) == 0) ok = 1;
    if (!ok) return nil;
    CIFilter *f = [[self alloc] init];
    CIFRec *r = filrec(f);
    r->name = name;
    return f;
}
+ (instancetype)filterWithName:(NSString *)name withInputParameters:(NSDictionary<NSString *, id> *)params {
    CIFilter *f = [self filterWithName:name];
    if (f && params) for (NSString *k in params) [f setValue:[params objectForKey:k] forKey:k];
    return f;
}
+ (NSArray<NSString *> *)filterNamesInCategory:(NSString *)category { (void)category; return @[@"CIColorMatrix", @"CIColorControls", @"CIGaussianBlur", @"CISourceOverCompositing"]; }
+ (NSArray<NSString *> *)filterNamesInCategories:(NSArray<NSString *> *)categories { (void)categories; return @[@"CIColorMatrix", @"CIColorControls", @"CIGaussianBlur", @"CISourceOverCompositing"]; }
- (NSString *)name { return filrec(self)->name; }
- (void)setName:(NSString *)n { filrec(self)->name = n; }
- (void)setDefaults { }
- (void)setValue:(id)value forKey:(NSString *)key {
    CIFRec *r = filrec(self);
    if (!key || !value) return;
    if ([key isEqualToString:kInputImageKey]) { r->input = (CIImage *)value; return; }
    if ([key isEqualToString:kBackgroundImageKey]) { r->background = (CIImage *)value; return; }
    if ([key isEqualToString:kRVector]) { r->mr = vec_comp(value, 0, 1); r->bias[0] = vec_comp(value, 4, 0); return; }
    if ([key isEqualToString:kGVector]) { r->mg = vec_comp(value, 1, 1); r->bias[1] = vec_comp(value, 4, 0); return; }
    if ([key isEqualToString:kBVector]) { r->mb = vec_comp(value, 2, 1); r->bias[2] = vec_comp(value, 4, 0); return; }
    if ([key isEqualToString:kAVector]) { r->ma = vec_comp(value, 3, 1); r->bias[3] = vec_comp(value, 4, 0); return; }
    if ([key isEqualToString:kBiasVector]) { for (int i = 0; i < 4; i++) r->bias[i] = vec_comp(value, i, 0); return; }
    if ([key isEqualToString:kBrightness]) { r->brightness = [value doubleValue]; return; }
    if ([key isEqualToString:kContrast]) { r->contrast = [value doubleValue]; return; }
    if ([key isEqualToString:kSaturation]) { r->saturation = [value doubleValue]; return; }
    if ([key isEqualToString:kRadius]) { r->blurRadius = [value doubleValue]; return; }
    if ([key isEqualToString:kIntensity]) { r->intensity = [value doubleValue]; return; }
    if ([key isEqualToString:kEV]) { r->ev = [value doubleValue]; return; }
    if ([key isEqualToString:kAngle]) { r->angle = [value doubleValue]; return; }
    if ([key isEqualToString:kLevels]) { r->levels = [value doubleValue]; return; }
    if ([key isEqualToString:kMonoColor]) { r->monoR = vec_comp(value, 0, 0.6); r->monoG = vec_comp(value, 1, 0.45); r->monoB = vec_comp(value, 2, 0.75); return; }
}
- (id)valueForKey:(NSString *)key { (void)key; return nil; }
- (CIImage *)outputImage {
    CIFRec *r = filrec(self);
    if (!r->input) return nil;
    const char *n = [r->name UTF8String];
    CIImage *out = [[CIImage alloc] init];
    CIImgRec *o = imgrec(out);
    free(o->pix.px);
    if (strcmp(n, "CIColorMatrix") == 0) { o->pix = ci_color_matrix(r); }
    else if (strcmp(n, "CIColorControls") == 0) { o->pix = ci_color_controls(r); }
    else if (strcmp(n, "CIGaussianBlur") == 0) { o->pix = ci_gaussian_blur(r); }
    else if (strcmp(n, "CISepiaTone") == 0) { o->pix = ci_sepia(r); }
    else if (strcmp(n, "CIColorInvert") == 0) { o->pix = ci_invert(r); }
    else if (strcmp(n, "CIExposureAdjust") == 0) { o->pix = ci_exposure(r); }
    else if (strcmp(n, "CIHueAdjust") == 0) { o->pix = ci_hue(r); }
    else if (strcmp(n, "CIColorPosterize") == 0) { o->pix = ci_posterize(r); }
    else if (strcmp(n, "CIColorMonochrome") == 0) { o->pix = ci_monochrome(r); }
    else if (strcmp(n, "CIPhotoEffectMono") == 0 || strcmp(n, "CIPhotoEffectNoir") == 0) {
        r->saturation = 0; r->brightness = 0; r->contrast = 1;
        o->pix = ci_color_controls(r);
    } else if (strcmp(n, "CISourceOverCompositing") == 0 || strcmp(n, "CISourceInCompositing") == 0 || strcmp(n, "CISourceAtopCompositing") == 0) {
        if (!r->background) { return nil; }
        if (strcmp(n, "CISourceOverCompositing") == 0) {
            // source over background (input over background)
            CIImage *comp = [r->input imageByCompositingOverImage:r->background];
            CIImgRec *ci = imgrec(comp);
            o->pix = cipix_copy(ci->pix);
        } else if (strcmp(n, "CISourceInCompositing") == 0) {
            CIImgRec *s = imgrec(r->input), *d = imgrec(r->background);
            o->pix = cipix_empty(s->pix.w, s->pix.h);
            for (int y = 0; y < s->pix.h && y < d->pix.h; y++) for (int x = 0; x < s->pix.w && x < d->pix.w; x++) {
                const unsigned char *sp = s->pix.px + ((size_t)y * s->pix.w + x) * 4;
                const unsigned char *dp = d->pix.px + ((size_t)y * d->pix.w + x) * 4;
                unsigned char *q = o->pix.px + ((size_t)y * s->pix.w + x) * 4;
                double a = sp[3] / 255.0 * dp[3] / 255.0;
                q[0] = sp[0]; q[1] = sp[1]; q[2] = sp[2]; q[3] = (unsigned char)(a * 255.0 + 0.5);
            }
        } else {
            CIImgRec *s = imgrec(r->input);
            o->pix = cipix_copy(s->pix);
        }
    } else {
        return nil;
    }
    return out;
}
@end

// ---- CIContext -------------------------------------------------------------
typedef struct { id obj; } CICtxRec;
static CICtxRec gCtx[32]; static int gCtxN;
@implementation CIContext
+ (instancetype)context { return [[self alloc] init]; }
+ (instancetype)contextWithOptions:(NSDictionary *)options { (void)options; return [[self alloc] init]; }
- (instancetype)init { self = [super init]; if (self) { gCtx[gCtxN++ % 32].obj = self; } return self; }
- (void *)createCGImage:(CIImage *)image fromRect:(CGRect)rect {
    if (!image) return NULL;
    CIImage *cropped = [image imageByCroppingToRect:rect];
    CIImgRec *r = imgrec(cropped);
    if (!r->pix.px) return NULL;
    return _dwCGImageCreateRGBA(r->pix.px, r->pix.w, r->pix.h);
}
- (void)render:(CIImage *)image toCVPixelBuffer:(void *)buf bounds:(CGRect)rect colorSpace:(void *)cs { (void)image; (void)buf; (void)rect; (void)cs; }
- (void)reclaimResources { }
- (void)clearCaches { }

// ---- P3.6: write PNG/JPEG/HEIF representations through ImageIO ------------
// CGImageDestinationCreateWithURL(type) + AddImage + Finalize from libImageIO.
// A CIImage's pixels are converted to a CGImage via createCGImage:fromRect:.

static BOOL ci_write_image(CIImage *image, NSURL *url, NSString *type, NSDictionary *options) {
    if (!image || !url || !type) return NO;
    CGRect ext = image.extent;
    // build the CGImage through a temporary CIContext
    CIContext *ctx = [CIContext context];
    void *img = [ctx createCGImage:image fromRect:ext];
    if (!img) return NO;
    // Build CFURL/CFString from C strings: the ImageIO C code reads paths via
    // CFURLCopyFileSystemPath, which does not see ObjC NSURL.fileURLWithPath.
    const char *p = NULL;
    {
        NSString *ps = [url path];
        if (ps) p = [ps UTF8String];
    }
    if (!p) { const char *u = [[url absoluteString] UTF8String]; if (u && strncmp(u, "file://", 7) == 0) p = u + 7; }
    const char *tn = [type UTF8String];
    if (!p || !tn) return NO;
    void *cpath = CFStringCreateWithCString(NULL, p, 0x08000100);
    void *cfurl = cpath ? CFURLCreateWithFileSystemPath(NULL, cpath, 0, 0) : NULL;
    void *cftype = CFStringCreateWithCString(NULL, tn, 0x08000100);
    if (!cfurl || !cftype) return NO;
    void *dst = CGImageDestinationCreateWithURL(cfurl, cftype, 1, NULL);
    if (!dst) return NO;
    // ImageIO's C side expects its own DWImage { int w, h; uint8_t *rgba; }
    // (the Swift CGImage object would be misinterpreted → crash).  Copy the
    // pixels out through _dwCGImageCopyPixels and build a DWImage.
    int w = 0, h = 0;
    const unsigned char *px = _dwCGImageCopyPixels(img, &w, &h);
    if (!px || w <= 0 || h <= 0) return NO;
    size_t nbytes = (size_t)w * (size_t)h * 4;
    unsigned char *copy = (unsigned char *)malloc(nbytes);
    if (!copy) return NO;
    memcpy(copy, px, nbytes);
    struct { int w, h; unsigned char *rgba; } dwimg = { w, h, copy };
    // NOTE: skip the props dictionary — bridging an ObjC NSDictionary into the
    // C ImageIO code crashed; quality stays at the encoder default.
    CGImageDestinationAddImage(dst, (void *)&dwimg, NULL);
    BOOL ok = CGImageDestinationFinalize(dst) ? YES : NO;
    free(copy);
    return ok;
}

- (BOOL)writePNGRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(int)format colorSpace:(void *)colorSpace options:(NSDictionary *)options error:(NSError **)errorPtr {
    (void)format; (void)colorSpace;
    if (errorPtr) *errorPtr = nil;
    return ci_write_image(image, url, @"public.png", options);
}
- (BOOL)writeJPEGRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url colorSpace:(void *)colorSpace options:(NSDictionary *)options error:(NSError **)errorPtr {
    (void)colorSpace;
    if (errorPtr) *errorPtr = nil;
    return ci_write_image(image, url, @"public.jpeg", options);
}
- (BOOL)writeHEIFRepresentationOfImage:(CIImage *)image toURL:(NSURL *)url format:(int)format colorSpace:(void *)colorSpace options:(NSDictionary *)options error:(NSError **)errorPtr {
    (void)format; (void)colorSpace;
    if (errorPtr) *errorPtr = nil;
    return ci_write_image(image, url, @"public.heic", options);
}
- (BOOL)writeHEIF10RepresentationOfImage:(CIImage *)image toURL:(NSURL *)url colorSpace:(void *)colorSpace options:(NSDictionary *)options error:(NSError **)errorPtr {
    (void)colorSpace;
    if (errorPtr) *errorPtr = nil;
    return ci_write_image(image, url, @"public.heic", options);
}
@end
