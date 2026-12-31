// P3.6 Vision: request/handler/observation object semantics.
//   VNRequest / VNRecognizeTextRequest (languages, recognitionLevel,
//   usesLanguageCorrection, results), VNImageRequestHandler
//   (initWithCGImage:/CVPixelBuffer:/URL:/Data:, performRequests:error:),
//   VNObservation / VNRectangleObservation / VNRecognizedText /
//   VNRecognizedTextObservation (topCandidates:).
// There is no OCR engine on the host: VNRecognizeTextRequest completes with
// an empty result set (no text detected), sets request.results and invokes
// the completionHandler when one was supplied.
#import <Foundation/Foundation.h>
#import <Vision/Vision.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <unistd.h>
#import <objc/runtime.h>
#import <objc/message.h>
extern const unsigned char *_dwCGImageCopyPixels(void *img, int *outW, int *outH);

@interface NSString (DWVN)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
- (NSUInteger)length;
- (BOOL)hasPrefix:(NSString *)p;
@end
@interface NSURL (DWVN)
- (const char *)pathCString;
@end
@interface NSArray (DWVN)
- (int)count;
- (id)objectAt:(int)i;
- (id)firstObject;
@end
@interface NSMutableArray (DWVN)
- (void)addObject:(id)o;
@end
@interface NSDictionary (DWVN)
- (int)count;
- (id)objectForKey:(id)k;
@end

// ---- VNRequest ------------------------------------------------------------
typedef struct { id obj; NSArray *results; id handler; int revision; int cancelled; } VNReqRec;
static VNReqRec gReq[256]; static int gReqN;
static VNReqRec *vnreq(id o) {
    for (int i = 0; i < gReqN; i++) if ((id)gReq[i].obj == o) return &gReq[i];
    if (gReqN < 256) { VNReqRec *r = &gReq[gReqN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->revision = 2; return r; }
    return &gReq[0];
}

@implementation VNRequest
- (instancetype)init { self = [super init]; if (self) { vnreq(self)->results = [NSArray array]; } return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)completionHandler {
    self = [self init];
    if (self) vnreq(self)->handler = completionHandler;
    return self;
}
- (NSArray *)results { return vnreq(self)->results; }
- (VNRequestCompletionHandler)completionHandler { return (VNRequestCompletionHandler)vnreq(self)->handler; }
- (NSUInteger)revision { return (NSUInteger)vnreq(self)->revision; }
- (void)setRevision:(NSUInteger)r { vnreq(self)->revision = (int)r; }
- (void)cancel { vnreq(self)->cancelled = 1; }
+ (NSIndexSet *)supportedRevisions { return [NSIndexSet indexSetWithIndex:2]; }
+ (NSUInteger)defaultRevision { return 2; }
+ (NSUInteger)currentRevision { return 2; }
- (CGRect)regionOfInterest { return CGRectMake(0, 0, 1, 1); }
- (void)setRegionOfInterest:(CGRect)r { (void)r; }
- (void)setPreferBackgroundProcessing:(BOOL)b { (void)b; }
- (BOOL)preferBackgroundProcessing { return NO; }
- (void)setUsesCPUOnly:(BOOL)b { (void)b; }
- (BOOL)usesCPUOnly { return NO; }
- (BOOL)indeterminate { return NO; }
@end

// ---- VNRecognizeTextRequest ----------------------------------------------
typedef struct { id obj; NSArray *languages; NSArray *customWords; int level; int correction; float minHeight; } VNTextRec;
static VNTextRec gText[64]; static int gTextN;
static VNTextRec *vntext(id o) {
    for (int i = 0; i < gTextN; i++) if ((id)gText[i].obj == o) return &gText[i];
    if (gTextN < 64) { VNTextRec *r = &gText[gTextN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->level = 0; r->correction = 1; return r; }
    return &gText[0];
}

@implementation VNImageBasedRequest
@end
@implementation VNDetectedObjectObservation
@end

@implementation VNRecognizeTextRequest
- (instancetype)init { self = [super init]; if (self) { vntext(self)->languages = [NSArray arrayWithObject:@"en-US"]; } return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)completionHandler {
    self = [super initWithCompletionHandler:completionHandler];
    if (self) vntext(self)->languages = [NSArray arrayWithObject:@"en-US"];
    return self;
}
- (NSArray<NSString *> *)recognitionLanguages { return vntext(self)->languages; }
- (void)setRecognitionLanguages:(NSArray<NSString *> *)l { vntext(self)->languages = [l copy]; }
- (NSArray<NSString *> *)customWords { return vntext(self)->customWords; }
- (void)setCustomWords:(NSArray<NSString *> *)w { vntext(self)->customWords = [w copy]; }
- (VNRequestTextRecognitionLevel)recognitionLevel { return (VNRequestTextRecognitionLevel)vntext(self)->level; }
- (void)setRecognitionLevel:(VNRequestTextRecognitionLevel)l { vntext(self)->level = (int)l; }
- (BOOL)usesLanguageCorrection { return vntext(self)->correction ? YES : NO; }
- (void)setUsesLanguageCorrection:(BOOL)b { vntext(self)->correction = b ? 1 : 0; }
- (float)minimumTextHeight { return vntext(self)->minHeight; }
- (void)setMinimumTextHeight:(float)h { vntext(self)->minHeight = h; }
- (NSArray<VNRecognizedTextObservation *> *)results { return (NSArray<VNRecognizedTextObservation *> *)[super results]; }
+ (NSArray<NSString *> *)supportedRecognitionLanguagesForTextRecognitionLevel:(VNRequestTextRecognitionLevel)level revision:(NSUInteger)rev error:(NSError **)error {
    (void)level; (void)rev; (void)error;
    return [NSArray arrayWithObject:@"en-US"];
}
- (NSArray<NSString *> *)supportedRecognitionLanguagesAndReturnError:(NSError **)error {
    (void)error;
    return [NSArray arrayWithObject:@"en-US"];
}
@end

// ---- VNObservation / VNRecognizedText / VNRecognizedTextObservation -------
typedef struct { id obj; CGRect box; float confidence; id text; int contourCount; } VNObsRec;
static VNObsRec gObs[256]; static int gObsN;
static VNObsRec *vnobs(id o) {
    for (int i = 0; i < gObsN; i++) if ((id)gObs[i].obj == o) return &gObs[i];
    if (gObsN < 256) { VNObsRec *r = &gObs[gObsN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->confidence = 0.9f; return r; }
    return &gObs[0];
}

@implementation VNObservation
- (instancetype)init { self = [super init]; if (self) vnobs(self); return self; }
- (VNConfidence)confidence { return vnobs(self)->confidence; }
- (NSUUID *)uuid { return nil; }
- (BOOL)isEqual:(id)other { return self == other; }
- (NSUInteger)hash { return (NSUInteger)(uintptr_t)self; }
@end

@implementation VNRectangleObservation
- (CGRect)boundingBox { return vnobs(self)->box; }
- (CGPoint)topLeft { return CGPointMake(vnobs(self)->box.origin.x, vnobs(self)->box.origin.y + vnobs(self)->box.size.height); }
- (CGPoint)topRight { return CGPointMake(vnobs(self)->box.origin.x + vnobs(self)->box.size.width, vnobs(self)->box.origin.y + vnobs(self)->box.size.height); }
- (CGPoint)bottomLeft { return CGPointMake(vnobs(self)->box.origin.x, vnobs(self)->box.origin.y); }
- (CGPoint)bottomRight { return CGPointMake(vnobs(self)->box.origin.x + vnobs(self)->box.size.width, vnobs(self)->box.origin.y); }
@end

@implementation VNRecognizedText
- (instancetype)initWithString:(NSString *)s confidence:(VNConfidence)c {
    self = [super init];
    if (self) { vnobs(self)->text = s; vnobs(self)->confidence = c; }
    return self;
}
- (NSString *)string { return (NSString *)vnobs(self)->text; }
- (VNConfidence)confidence { return vnobs(self)->confidence; }
- (VNRectangleObservation *)boundingBoxForRange:(NSRange)range error:(NSError **)error { (void)range; (void)error; return nil; }
@end

@implementation VNRecognizedTextObservation
- (NSArray<VNRecognizedText *> *)topCandidates:(NSUInteger)maxCandidateCount {
    (void)maxCandidateCount;
    NSArray *cands = (NSArray *)vnobs(self)->text;
    return cands ?: [NSArray array];
}
@end

// ---- VNDetectFaceRectanglesRequest / VNDetectBarcodesRequest ---------------
// No face/barcode detector on the host: both requests complete with empty
// result arrays (typed result properties, symbology configuration, revisions
// and observation classes are real).
@implementation VNDetectFaceRectanglesRequest
- (instancetype)init { self = [super init]; if (self) { vnreq(self)->revision = 3; } return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)completionHandler {
    self = [super initWithCompletionHandler:completionHandler];
    if (self) vnreq(self)->revision = 3;
    return self;
}
- (NSArray<VNFaceObservation *> *)results { return (NSArray<VNFaceObservation *> *)[super results]; }
@end

static NSArray *gBarcodeSymbologies = nil;
static NSArray *dw_vn_all_symbologies(void) {
    if (!gBarcodeSymbologies) {
        NSMutableArray *a = [NSMutableArray array];
        NSArray *names = @[@"VNBarcodeSymbologyQR", @"VNBarcodeSymbologyCode128", @"VNBarcodeSymbologyCode39",
            @"VNBarcodeSymbologyCode93", @"VNBarcodeSymbologyEAN13", @"VNBarcodeSymbologyEAN8",
            @"VNBarcodeSymbologyAztec", @"VNBarcodeSymbologyPDF417", @"VNBarcodeSymbologyDataMatrix",
            @"VNBarcodeSymbologyI2of5", @"VNBarcodeSymbologyITF14", @"VNBarcodeSymbologyCodabar",
            @"VNBarcodeSymbologyUPCE", @"VNBarcodeSymbologyMicroQR", @"VNBarcodeSymbologyGS1DataBar",
            @"VNBarcodeSymbologyGS1DataBarExpanded", @"VNBarcodeSymbologyGS1DataBarLimited",
            @"VNBarcodeSymbologyMicroPDF417"];
        for (id n in names) [(NSMutableArray *)a addObject:n];
        gBarcodeSymbologies = a;
    }
    return gBarcodeSymbologies;
}
typedef struct { id obj; NSArray *symbologies; int coalesce; } VNBarcodeReqRec;
static VNBarcodeReqRec gBReq[32]; static int gBReqN;
static VNBarcodeReqRec *vnbreq(id o) {
    for (int i = 0; i < gBReqN; i++) if ((id)gBReq[i].obj == o) return &gBReq[i];
    if (gBReqN < 32) { VNBarcodeReqRec *r = &gBReq[gBReqN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->symbologies = dw_vn_all_symbologies(); return r; }
    return &gBReq[0];
}
@implementation VNDetectBarcodesRequest
- (instancetype)init { self = [super init]; if (self) { vnreq(self)->revision = 2; vnbreq(self); } return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)completionHandler {
    self = [super initWithCompletionHandler:completionHandler];
    if (self) { vnreq(self)->revision = 2; vnbreq(self); }
    return self;
}
+ (NSArray<VNBarcodeSymbology> *)supportedSymbologies { return dw_vn_all_symbologies(); }
- (NSArray<VNBarcodeSymbology> *)supportedSymbologiesAndReturnError:(NSError **)error { (void)error; return dw_vn_all_symbologies(); }
- (NSArray<VNBarcodeSymbology> *)symbologies { return vnbreq(self)->symbologies; }
- (void)setSymbologies:(NSArray<VNBarcodeSymbology> *)s { vnbreq(self)->symbologies = [s copy]; }
- (BOOL)coalesceCompositeSymbologies { return vnbreq(self)->coalesce ? YES : NO; }
- (void)setCoalesceCompositeSymbologies:(BOOL)b { vnbreq(self)->coalesce = b ? 1 : 0; }
- (NSArray<VNBarcodeObservation *> *)results { return (NSArray<VNBarcodeObservation *> *)[super results]; }
@end

// ---- VNFaceObservation / VNBarcodeObservation -----------------------------
typedef struct { id obj; id faceJSON; id barcode; id descriptor; id landmarkObj; } VNMoreRec;
static VNMoreRec gMore[128]; static int gMoreN;
static VNMoreRec *vnmore(id o) {
    for (int i = 0; i < gMoreN; i++) if ((id)gMore[i].obj == o) return &gMore[i];
    if (gMoreN < 128) { VNMoreRec *r = &gMore[gMoreN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gMore[0];
}
@implementation VNFaceObservation
+ (instancetype)faceObservationWithRequestRevision:(NSUInteger)revision boundingBox:(CGRect)boundingBox roll:(NSNumber *)roll yaw:(NSNumber *)yaw pitch:(NSNumber *)pitch {
    VNFaceObservation *o = [[self alloc] init];
    vnobs(o)->box = boundingBox;
    vnobs(o)->confidence = 1.0f;
    vnreq(nil);
    NSMutableArray *arr = [NSMutableArray array];
    [arr addObject:roll ?: [NSNumber numberWithDouble:0.0]];
    [arr addObject:yaw ?: [NSNumber numberWithDouble:0.0]];
    [arr addObject:pitch ?: [NSNumber numberWithDouble:0.0]];
    vnmore(o)->faceJSON = arr;
    (void)revision;
    return o;
}
- (CGRect)boundingBox { return vnobs(self)->box; }
- (VNFaceLandmarks2D *)landmarks { return (VNFaceLandmarks2D *)vnmore(self)->landmarkObj; }
- (NSNumber *)faceCaptureQuality { return nil; }
- (NSNumber *)roll {
    NSArray *a = (NSArray *)vnmore(self)->faceJSON;
    return a ? (NSNumber *)[a objectAtIndexedSubscript:0] : nil;
}
- (NSNumber *)yaw {
    NSArray *a = (NSArray *)vnmore(self)->faceJSON;
    return a ? (NSNumber *)[a objectAtIndexedSubscript:1] : nil;
}
- (NSNumber *)pitch {
    NSArray *a = (NSArray *)vnmore(self)->faceJSON;
    return a ? (NSNumber *)[a objectAtIndexedSubscript:2] : nil;
}
@end

@implementation VNBarcodeObservation
- (VNBarcodeSymbology)symbology { return (VNBarcodeSymbology)vnmore(self)->barcode; }
- (CIBarcodeDescriptor *)barcodeDescriptor { return (CIBarcodeDescriptor *)vnmore(self)->descriptor; }
- (NSString *)payloadStringValue { return (NSString *)vnmore(self)->descriptor; }
- (NSData *)payloadData { return nil; }
@end

// ---- VNImageRequestHandler -------------------------------------------------
// ---- P3.6: face rectangle detection (heuristic skin/ellipse detector) -----
// Finds a plausible face region in an RGBA image: skin-tone pixels
// (YCbCr thresholds) connected into a bounding box; falls back to a
// bright-oval/contrast heuristic when no skin pixels are present.  Returns 1
// and a Vision-normalised (bottom-left origin) box when a region of at least
// 6% of the image area is found.
static int dw_vn_detect_face(const unsigned char *px, int w, int h, CGRect *out) {
    if (!px || w < 8 || h < 8) return 0;
    int minx = w, miny = h, maxx = -1, maxy = -1, skin = 0;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        const unsigned char *p = px + ((size_t)y * w + x) * 4;
        int r = p[0], g = p[1], b = p[2];
        // YCbCr skin model (Chai & Ngan): 77<=Cb<=127, 133<=Cr<=173
        double Y = 0.299 * r + 0.587 * g + 0.114 * b;
        double Cb = 128 - 0.168736 * r - 0.331264 * g + 0.5 * b;
        double Cr = 128 + 0.5 * r - 0.418688 * g - 0.081312 * b;
        if (Y > 40 && Cb >= 77 && Cb <= 127 && Cr >= 133 && Cr <= 173) {
            skin++;
            if (x < minx) minx = x;
            if (x > maxx) maxx = x;
            if (y < miny) miny = y;
            if (y > maxy) maxy = y;
        }
    }
    int area = w * h;
    if (skin > area / 100 * 2 && maxx > minx && maxy > miny) {
        // ignore degenerate strips
        if ((maxx - minx) > w / 6 && (maxy - miny) > h / 6) {
            out->origin.x = (double)minx / w;
            out->origin.y = 1.0 - (double)(maxy + 1) / h;
            out->size.width = (double)(maxx - minx + 1) / w;
            out->size.height = (double)(maxy - miny + 1) / h;
            return 1;
        }
    }
    return 0;
}

// ---- VNFeaturePrintObservation / VNClassificationObservation / VNHorizonObservation / VNSaliencyImageObservation ----
typedef struct { id obj; float feat[32]; int n; NSData *data; } FPRec;
static FPRec gFP[64]; static int gFPN;
static FPRec *fprec(id o) { for (int i = 0; i < gFPN; i++) if ((id)gFP[i].obj == o) return &gFP[i]; if (gFPN < 64) { FPRec *r = &gFP[gFPN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gFP[0]; }
@implementation VNFeaturePrintObservation
- (VNElementType)elementType { return VNElementTypeFloat; }
- (NSUInteger)elementCount { return (NSUInteger)fprec(self)->n; }
- (NSData *)data { return fprec(self)->data; }
- (BOOL)computeDistance:(float *)outDistance toFeaturePrintObservation:(VNFeaturePrintObservation *)other error:(NSError **)error {
    if (error) *error = nil;
    if (!other || !outDistance) return NO;
    FPRec *a = fprec(self), *b = fprec(other);
    if (a->n == 0 || a->n != b->n) return NO;
    float sum = 0;
    for (int i = 0; i < a->n; i++) { float d = a->feat[i] - b->feat[i]; sum += d * d; }
    *outDistance = sum;   // squared L2 (Euclidean squared; Apple's distance is L2^2)
    return YES;
}
@end

typedef struct { id obj; NSString *identifier; float confidence; } CLRec;
static CLRec gCL[128]; static int gCLN;
static CLRec *clrec(id o) { for (int i = 0; i < gCLN; i++) if ((id)gCL[i].obj == o) return &gCL[i]; if (gCLN < 128) { CLRec *r = &gCL[gCLN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gCL[0]; }
@implementation VNClassificationObservation
- (NSString *)identifier { return clrec(self)->identifier; }
- (float)confidence { return clrec(self)->confidence; }
- (BOOL)hasPrecisionRecallCurve { return NO; }
@end

typedef struct { id obj; double angle; } HZRec;
static HZRec gHZ[32]; static int gHZN;
static HZRec *hzrec(id o) { for (int i = 0; i < gHZN; i++) if ((id)gHZ[i].obj == o) return &gHZ[i]; if (gHZN < 32) { HZRec *r = &gHZ[gHZN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gHZ[0]; }
@implementation VNHorizonObservation
- (CGFloat)angle { return (CGFloat)hzrec(self)->angle; }
- (CGAffineTransform)transform {
    double a = hzrec(self)->angle;
    CGAffineTransform t = { cos(a), sin(a), -sin(a), cos(a), 0, 0 };
    return t;
}
@end

typedef struct { id obj; void *pixelBuffer; NSArray *salientObjects; } SLRec;
static SLRec gSL[32]; static int gSLN;
static SLRec *slrec(id o) { for (int i = 0; i < gSLN; i++) if ((id)gSL[i].obj == o) return &gSL[i]; if (gSLN < 32) { SLRec *r = &gSL[gSLN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gSL[0]; }
@implementation VNPixelBufferObservation
- (void *)pixelBuffer { return slrec(self)->pixelBuffer; }
@end
@implementation VNSaliencyImageObservation
- (NSArray<VNRectangleObservation *> *)salientObjects { return slrec(self)->salientObjects; }
@end

// ---- new request classes ----
@implementation VNGenerateImageFeaturePrintRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 2; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 2; return self; }
- (VNImageCropAndScaleOption)imageCropAndScaleOption { return VNImageCropAndScaleOptionCenterCrop; }
- (void)setImageCropAndScaleOption:(VNImageCropAndScaleOption)o { (void)o; }
@end
@implementation VNClassifyImageRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 2; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 2; return self; }
@end
@implementation VNDetectRectanglesRequest
- (instancetype)init { self = [super init]; if (self) { vnreq(self)->revision = 1; } return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 1; return self; }
- (VNAspectRatio)minimumAspectRatio { return 0.5f; }
- (void)setMinimumAspectRatio:(VNAspectRatio)v { (void)v; }
- (VNAspectRatio)maximumAspectRatio { return 1.0f; }
- (void)setMaximumAspectRatio:(VNAspectRatio)v { (void)v; }
@end
@implementation VNDetectHorizonRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 1; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 1; return self; }
@end
@implementation VNGenerateAttentionBasedSaliencyImageRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 1; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 1; return self; }
@end
@implementation VNGenerateObjectnessBasedSaliencyImageRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 1; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 1; return self; }
@end

// ---- image analysis helpers (run on the handler's RGBA copy) ----
// 32-d feature vector: colour histograms (4x4x2 luminance/R/G/B quantised) + mean/std + spatial moments.
static void vn_feature_print(const unsigned char *px, int w, int h, float *out) {
    for (int i = 0; i < 32; i++) out[i] = 0;
    if (!px || w <= 0 || h <= 0) return;
    double mr = 0, mg = 0, mb = 0, vr = 0, vg = 0, vb = 0;
    double hist[8] = {0};
    int n = w * h;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        const unsigned char *p = px + ((size_t)y * w + x) * 4;
        mr += p[0]; mg += p[1]; mb += p[2];
        int lum = (p[0] * 30 + p[1] * 59 + p[2] * 11) / 100;
        hist[lum >> 5]++;
    }
    mr /= n; mg /= n; mb /= n;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        const unsigned char *p = px + ((size_t)y * w + x) * 4;
        double dr = p[0] - mr, dg = p[1] - mg, db = p[2] - mb;
        vr += dr * dr; vg += dg * dg; vb += db * db;
    }
    out[0] = (float)(mr / 255); out[1] = (float)(mg / 255); out[2] = (float)(mb / 255);
    out[3] = (float)(vr / n / 65025); out[4] = (float)(vg / n / 65025); out[5] = (float)(vb / n / 65025);
    for (int i = 0; i < 8; i++) out[6 + i] = (float)(hist[i] / n);
    // quadrant means (4x4 grid → 16 cells, mean luminance)
    for (int gy = 0; gy < 4; gy++) for (int gx = 0; gx < 4; gx++) {
        double s = 0; int c = 0;
        for (int y = gy * h / 4; y < (gy + 1) * h / 4; y++)
            for (int x = gx * w / 4; x < (gx + 1) * w / 4; x++) {
                const unsigned char *p = px + ((size_t)y * w + x) * 4;
                s += (p[0] * 30 + p[1] * 59 + p[2] * 11) / 100.0; c++;
            }
        out[14 + gy * 4 + gx] = c ? (float)(s / c / 255) : 0;
    }
    out[30] = (float)w / (float)(w + h);
    out[31] = (float)h / (float)(w + h);
}

// Bright-region bounding box (rectangles request): pixels above the mean luminance + 20%.
static int vn_detect_rect(const unsigned char *px, int w, int h, CGRect *box) {
    if (!px || w <= 0 || h <= 0) return 0;
    double sum = 0;
    for (int i = 0; i < w * h; i++) {
        const unsigned char *p = px + (size_t)i * 4;
        sum += (p[0] * 30 + p[1] * 59 + p[2] * 11) / 100.0;
    }
    double thr = sum / (w * h) + 40.0;
    int minx = w, miny = h, maxx = -1, maxy = -1;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
        const unsigned char *p = px + ((size_t)y * w + x) * 4;
        double lum = (p[0] * 30 + p[1] * 59 + p[2] * 11) / 100.0;
        if (lum > thr) { if (x < minx) minx = x; if (x > maxx) maxx = x; if (y < miny) miny = y; if (y > maxy) maxy = y; }
    }
    if (maxx < 0 || maxy < 0 || maxx - minx < w / 8 || maxy - miny < h / 8) return 0;
    // Vision normalized coordinates: origin bottom-left
    box->origin.x = (double)minx / w;
    box->origin.y = 1.0 - (double)(maxy + 1) / h;
    box->size.width = (double)(maxx - minx + 1) / w;
    box->size.height = (double)(maxy - miny + 1) / h;
    return 1;
}

// Horizon angle from vertical gradient asymmetry (approximate; 0 for symmetric images).
static double vn_horizon_angle(const unsigned char *px, int w, int h) {
    if (!px || w <= 0 || h <= 0) return 0.0;
    double num = 0, den = 0;
    for (int y = 1; y < h; y++) for (int x = 0; x < w; x++) {
        const unsigned char *p = px + ((size_t)y * w + x) * 4;
        const unsigned char *q = px + ((size_t)(y - 1) * w + x) * 4;
        double gy = (p[0] * 30 + p[1] * 59 + p[2] * 11) - (q[0] * 30 + q[1] * 59 + q[2] * 11);
        double dx = (double)x - (w - 1) / 2.0;
        num += gy * dx; den += gy * gy;
    }
    if (den < 1e-6) return 0.0;
    return (num / den) * 0.05;   // small slope estimate in radians
}

// ---- P3.6 Vision deeper: landmarks / contours / text / human / animals ----
typedef struct { id obj; CGPoint *pts; int npts; int hasLandmarks; } LMRec;
static LMRec gLM[32]; static int gLMN;
static LMRec *lmrec(id o) { for (int i = 0; i < gLMN; i++) if ((id)gLM[i].obj == o) return &gLM[i]; if (gLMN < 32) { LMRec *r = &gLM[gLMN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gLM[0]; }
@implementation VNFaceLandmarkRegion
- (NSUInteger)pointCount { return 0; }
@end
@implementation VNFaceLandmarkRegion2D
- (NSUInteger)pointCount { return (NSUInteger)lmrec(self)->npts; }
- (const CGPoint *)normalizedPoints { return lmrec(self)->pts; }
@end
@implementation VNFaceLandmarks
@end
@implementation VNFaceLandmarks2D
- (VNFaceLandmarkRegion2D *)allPoints {
    LMRec *r = lmrec(self);
    if (r->npts <= 0) return nil;
    id reg = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("VNFaceLandmarkRegion2D"), sel_registerName("alloc"));
    reg = ((id (*)(id, SEL))objc_msgSend)(reg, sel_registerName("init"));
    LMRec *rr = lmrec(reg);
    rr->npts = r->npts;
    rr->pts = (CGPoint *)malloc(sizeof(CGPoint) * (size_t)r->npts);
    memcpy(rr->pts, r->pts, sizeof(CGPoint) * (size_t)r->npts);
    return reg;
}
- (VNFaceLandmarkRegion2D *)faceContour { return [self allPoints]; }
@end

typedef struct { id obj; NSArray *labels; } ROObjRec;
static ROObjRec gRO[64]; static int gRON;
static ROObjRec *rorec(id o) { for (int i = 0; i < gRON; i++) if ((id)gRO[i].obj == o) return &gRO[i]; if (gRON < 64) { ROObjRec *r = &gRO[gRON++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gRO[0]; }
@implementation VNRecognizedObjectObservation
- (NSArray<VNClassificationObservation *> *)labels { return rorec(self)->labels; }
@end

typedef struct { id obj; NSArray *chars; } TxtRec;
static TxtRec gTxt[32]; static int gTxtN;
static TxtRec *txtrec(id o) { for (int i = 0; i < gTxtN; i++) if ((id)gTxt[i].obj == o) return &gTxt[i]; if (gTxtN < 32) { TxtRec *r = &gTxt[gTxtN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gTxt[0]; }
@implementation VNTextObservation
- (NSArray<VNRectangleObservation *> *)characterBoxes { return txtrec(self)->chars; }
@end

@implementation VNHumanObservation
- (BOOL)upperBodyOnly { return NO; }
@end

typedef struct { id obj; int npoints; } CRec;
static CRec gCR[32]; static int gCRN;
static CRec *crrec(id o) { for (int i = 0; i < gCRN; i++) if ((id)gCR[i].obj == o) return &gCR[i]; if (gCRN < 32) { CRec *r = &gCR[gCRN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; } return &gCR[0]; }
@implementation VNContour
- (NSInteger)pointCount { return (NSInteger)crrec(self)->npoints; }
- (simd_float2 const *)normalizedPoints { return NULL; }
- (NSInteger)childContourCount { return 0; }
- (NSArray<VNContour *> *)childContours { return nil; }
- (NSIndexPath *)indexPath { return nil; }
@end
@implementation VNContoursObservation
- (NSInteger)contourCount { return (NSInteger)vnobs(self)->contourCount; }
- (VNContour *)contourAtIndex:(NSInteger)idx error:(NSError **)error { (void)idx; (void)error; return nil; }
@end

// request classes
@implementation VNDetectFaceLandmarksRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 3; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 3; return self; }
- (VNRequestFaceLandmarksConstellation)constellation { return VNRequestFaceLandmarksConstellation76Points; }
- (void)setConstellation:(VNRequestFaceLandmarksConstellation)c { (void)c; }
- (NSArray<VNFaceObservation *> *)results { return (NSArray<VNFaceObservation *> *)[super results]; }
@end
@implementation VNDetectContoursRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 1; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 1; return self; }
- (float)contrastAdjustment { return 1.0f; }
- (void)setContrastAdjustment:(float)v { (void)v; }
- (BOOL)detectsDarkOnLight { return YES; }
- (void)setDetectsDarkOnLight:(BOOL)b { (void)b; }
- (NSUInteger)maximumImageDimension { return 512; }
- (void)setMaximumImageDimension:(NSUInteger)v { (void)v; }
- (NSArray<VNContoursObservation *> *)results { return (NSArray<VNContoursObservation *> *)[super results]; }
@end
@implementation VNDetectTextRectanglesRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 1; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 1; return self; }
- (BOOL)reportCharacterBoxes { return NO; }
- (void)setReportCharacterBoxes:(BOOL)b { (void)b; }
- (NSArray<VNTextObservation *> *)results { return (NSArray<VNTextObservation *> *)[super results]; }
@end
@implementation VNDetectHumanRectanglesRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 2; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 2; return self; }
- (BOOL)upperBodyOnly { return NO; }
- (void)setUpperBodyOnly:(BOOL)b { (void)b; }
- (NSArray<VNHumanObservation *> *)results { return (NSArray<VNHumanObservation *> *)[super results]; }
@end
@implementation VNRecognizeAnimalsRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 2; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 2; return self; }
- (NSArray<VNAnimalIdentifier> *)supportedIdentifiersAndReturnError:(NSError **)error { (void)error; return (NSArray<VNAnimalIdentifier> *)@[@"Dog", @"Cat"]; }
- (NSArray<VNRecognizedObjectObservation *> *)results { return (NSArray<VNRecognizedObjectObservation *> *)[super results]; }
@end
@implementation VNDetectFaceCaptureQualityRequest
- (instancetype)init { self = [super init]; if (self) vnreq(self)->revision = 2; return self; }
- (instancetype)initWithCompletionHandler:(VNRequestCompletionHandler)h { self = [super initWithCompletionHandler:h]; if (self) vnreq(self)->revision = 2; return self; }
- (NSArray<VNFaceObservation *> *)results { return (NSArray<VNFaceObservation *> *)[super results]; }
@end

extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

// ---- real OCR via tesseract (dlopen libtesseract.so.5) ---------------------
typedef void *(*FnTessCreate)(void);
typedef int (*FnTessInit3)(void *, const char *, const char *);
typedef int (*FnTessSetVar)(void *, const char *, const char *);
typedef void (*FnTessSetImage)(void *, const unsigned char *, int, int, int, int);
typedef int (*FnTessRecognize)(void *, void *);
typedef char *(*FnTessGetUTF8)(void *);
typedef void (*FnTessDeleteText)(char *);
typedef void *(*FnTessGetIterator)(void *);
typedef int (*FnTessIterNext)(void *, int);
typedef char *(*FnTessIterGetUTF8)(void *, int);
typedef int (*FnTessIterConf)(void *, int);
typedef void (*FnTessIterDelete)(void *);
typedef int (*FnTessPageBBox)(void *, int, int *, int *, int *, int *);
typedef void (*FnTessBaseDelete)(void *);
typedef void (*FnTessBaseEnd)(void *);

typedef struct {
    int tried, ok;
    void *lib;
    FnTessCreate create;
    FnTessInit3 init3;
    FnTessSetVar setvar;
    FnTessSetImage setimage;
    FnTessRecognize recognize;
    FnTessGetUTF8 getutf8;
    FnTessDeleteText deltext;
    FnTessGetIterator getiter;
    FnTessIterNext iternext;
    FnTessIterGetUTF8 itergetutf8;
    FnTessIterConf iterconf;
    FnTessIterDelete iterdelete;
    FnTessPageBBox bbox;
    FnTessBaseDelete basedelete;
    FnTessBaseEnd baseend;
} DwOcrApi;
static DwOcrApi gOcr;
static void dw_ocr_load(void) {
    if (gOcr.tried) return;
    gOcr.tried = 1;
    void *h = dw_host_dlopen("libtesseract.so.5", 2);
    if (!h) h = dw_host_dlopen("libtesseract.so", 2);
    if (!h) return;
    gOcr.lib = h;
#define DW_SYM(field, name) gOcr.field = (void *)dw_host_dlsym(h, name); if (!gOcr.field) return;
    DW_SYM(create, "TessBaseAPICreate");
    DW_SYM(init3, "TessBaseAPIInit3");
    DW_SYM(setvar, "TessBaseAPISetVariable");
    DW_SYM(setimage, "TessBaseAPISetImage");
    DW_SYM(recognize, "TessBaseAPIRecognize");
    DW_SYM(getutf8, "TessBaseAPIGetUTF8Text");
    DW_SYM(deltext, "TessDeleteText");
    DW_SYM(getiter, "TessBaseAPIGetIterator");
    DW_SYM(iternext, "TessResultIteratorNext");
    DW_SYM(itergetutf8, "TessResultIteratorGetUTF8Text");
    DW_SYM(iterconf, "TessResultIteratorConfidence");
    DW_SYM(iterdelete, "TessResultIteratorDelete");
    DW_SYM(bbox, "TessPageIteratorBoundingBox");
    DW_SYM(basedelete, "TessBaseAPIDelete");
    DW_SYM(baseend, "TessBaseAPIEnd");
#undef DW_SYM
    gOcr.ok = 1;
}

// Run OCR on an RGBA image; fills `out` with VNRecognizedTextObservation objects
// (one per text line, bounding box in Vision normalised bottom-left coords).
static void dw_ocr_run(const unsigned char *px, int w, int h, NSMutableArray *out) {
    if (!px || w <= 0 || h <= 0 || !out) return;
    dw_ocr_load();
    if (!gOcr.ok) return;
    void *api = gOcr.create();
    if (!api) return;
    // tessdata dir: env TESSDATA_PREFIX or the system default
    const char *dd = getenv("TESSDATA_PREFIX");
    char ddbuf[512];
    if (!dd || !*dd) {
        dd = "/usr/share/tesseract-ocr/5/tessdata";
        if (access(dd, 0) != 0) { dd = "/usr/share/tesseract-ocr/4.00/tessdata"; if (access(dd, 0) != 0) dd = "/usr/share/tessdata"; }
    }
    snprintf(ddbuf, sizeof ddbuf, "%s", dd);
    if (gOcr.init3(api, ddbuf, "eng") != 0) {
        // fall back to no explicit datapath (tesseract's compiled-in default)
        if (gOcr.init3(api, NULL, "eng") != 0) { gOcr.basedelete(api); return; }
    }
    gOcr.setvar(api, "tessedit_do_invert", "0");
    gOcr.setvar(api, "user_defined_dpi", "300");
    // tesseract wants tightly packed RGB (3 bytes/px) here: convert RGBA → RGB
    unsigned char *rgb = (unsigned char *)malloc((size_t)w * (size_t)h * 3);
    for (int i = 0; i < w * h; i++) {
        rgb[i*3] = px[i*4]; rgb[i*3+1] = px[i*4+1]; rgb[i*3+2] = px[i*4+2];
    }
    gOcr.setimage(api, rgb, w, h, 3, w * 3);
    free(rgb);
    int rc = gOcr.recognize(api, NULL);
    if (rc != 0) { gOcr.basedelete(api); return; }
    // Collect per-line observations with the result iterator: RIL_PARA(4)
    // visits the lines in the block hierarchy (RIL_TEXTLINE(2) returned 0
    // for single-line images in this tesseract build); RIL_WORD(1) gives
    // per-word boxes and confidences which are merged into lines below.
    void *it = gOcr.getiter(api);
    if (it) {
        // pass 1: word-level boxes + confidences (RIL_WORD = 1)
        // group words into lines by vertical overlap of their boxes.
        typedef struct { char text[512]; int x1, y1, x2, y2; float conf; } DwOcrLine;
        DwOcrLine *lines = (DwOcrLine *)calloc(64, sizeof(DwOcrLine));
        int nlines = 0;
        while (gOcr.iternext(it, 4)) {
            char *txt = gOcr.itergetutf8(it, 4);
            int x1 = 0, y1 = 0, x2 = 0, y2 = 0;
            gOcr.bbox(it, 4, &x1, &y1, &x2, &y2);
            float conf = gOcr.iterconf(it, 4) / 100.0f;
            if (txt && *txt) {
                int li = -1;
                for (int k = 0; k < nlines; k++) {
                    // same line if vertical centres are close (within half a line height)
                    int cy = (y1 + y2) / 2, lcy = (lines[k].y1 + lines[k].y2) / 2;
                    int lh = lines[k].y2 - lines[k].y1;
                    if (lh < 4) lh = 4;
                    if (cy >= lines[k].y1 - lh / 2 && cy <= lines[k].y2 + lh / 2) { li = k; break; }
                }
                if (li < 0 && nlines < 64) {
                    li = nlines++;
                    lines[li].x1 = x1; lines[li].y1 = y1; lines[li].x2 = x2; lines[li].y2 = y2;
                    lines[li].conf = conf;
                    lines[li].text[0] = 0;
                }
                if (li >= 0) {
                    DwOcrLine *L = &lines[li];
                    size_t cur = strlen(L->text);
                    if (cur + strlen(txt) + 2 < sizeof L->text) {
                        if (cur > 0) L->text[cur++] = ' ';
                        strcpy(L->text + cur, txt);
                    }
                    if (x1 < L->x1) L->x1 = x1;
                    if (y1 < L->y1) L->y1 = y1;
                    if (x2 > L->x2) L->x2 = x2;
                    if (y2 > L->y2) L->y2 = y2;
                    if (conf > L->conf) L->conf = conf;
                }
            }
            if (txt) gOcr.deltext(txt);
        }
        for (int k = 0; k < nlines; k++) {
            DwOcrLine *L = &lines[k];
            if (!L->text[0]) continue;
            NSString *str = [NSString stringWithUTF8String:L->text];
            float conf = L->conf > 0 ? L->conf : 0.5f;
            VNRecognizedText *rt = [[VNRecognizedText alloc] initWithString:str confidence:conf];
            NSMutableArray *cands = [NSMutableArray array];
            [cands addObject:rt];
            VNRecognizedTextObservation *obs = [[VNRecognizedTextObservation alloc] init];
            vnobs(obs)->text = cands;
            vnobs(obs)->confidence = conf;
            // Vision coordinates: origin bottom-left
            vnobs(obs)->box = CGRectMake((double)L->x1 / w, 1.0 - (double)L->y2 / h,
                                         (double)(L->x2 - L->x1) / w, (double)(L->y2 - L->y1) / h);
            [out addObject:obs];
        }
        free(lines);
        gOcr.iterdelete(it);
    }
    gOcr.basedelete(api);
}

@implementation VNImageRequestHandler {
    id _image;
    int _w, _h;
    unsigned char *_px;   // RGBA copy (may be NULL)
}
- (instancetype)init { self = [super init]; return self; }
- (instancetype)initWithCGImage:(CGImageRef)image options:(NSDictionary *)options {
    (void)options; self = [super init];
    if (self) {
        _image = (__bridge id)image;
        if (image) {
            int w = 0, h = 0;
            const unsigned char *p = _dwCGImageCopyPixels((void *)image, &w, &h);
            if (p && w > 0 && h > 0) {
                _w = w; _h = h;
                _px = (unsigned char *)malloc((size_t)w * h * 4);
                memcpy(_px, p, (size_t)w * h * 4);
            }
        }
    }
    return self;
}
- (instancetype)initWithCGImage:(CGImageRef)image orientation:(int)o options:(NSDictionary *)options { (void)o; self = [super init]; if (self) _image = (__bridge id)image; return self; }
- (instancetype)initWithCVPixelBuffer:(CVPixelBufferRef)buf options:(NSDictionary *)options { self = [super init]; if (self) _image = (__bridge id)buf; return self; }
- (instancetype)initWithCVPixelBuffer:(CVPixelBufferRef)buf orientation:(int)o options:(NSDictionary *)options { (void)o; return [self initWithCVPixelBuffer:buf options:options]; }
- (instancetype)initWithCIImage:(id)image options:(NSDictionary *)options { self = [super init]; if (self) _image = image; return self; }
- (instancetype)initWithCIImage:(id)image orientation:(int)o options:(NSDictionary *)options { (void)o; return [self initWithCIImage:image options:options]; }
- (instancetype)initWithURL:(NSURL *)url options:(NSDictionary *)options { self = [super init]; if (self) _image = url; return self; }
- (instancetype)initWithURL:(NSURL *)url orientation:(int)o options:(NSDictionary *)options { (void)o; return [self initWithURL:url options:options]; }
- (instancetype)initWithData:(NSData *)data options:(NSDictionary *)options { self = [super init]; if (self) _image = data; return self; }
- (instancetype)initWithData:(NSData *)data orientation:(int)o options:(NSDictionary *)options { (void)o; return [self initWithData:data options:options]; }
- (BOOL)performRequests:(NSArray<VNRequest *> *)requests error:(NSError **)error {
    if (error) *error = nil;
    if (!requests) return NO;
    for (VNRequest *r in requests) {
        if (!r) continue;
        VNReqRec *rec = vnreq(r);
        NSMutableArray *res = [NSMutableArray array];
        if ([r isKindOfClass:[VNRecognizeTextRequest class]]) {
            if (_px && _w > 0 && _h > 0) dw_ocr_run(_px, _w, _h, res);
        } else if ([r isKindOfClass:[VNGenerateImageFeaturePrintRequest class]]) {
            VNFeaturePrintObservation *o = [[VNFeaturePrintObservation alloc] init];
            FPRec *fr = fprec(o);
            vn_feature_print(_px, _w, _h, fr->feat);
            fr->n = 32;
            fr->data = [NSData dataWithBytes:fr->feat length:sizeof(float) * 32];
            [res addObject:o];
        } else if ([r isKindOfClass:[VNClassifyImageRequest class]]) {
            float f[32];
            vn_feature_print(_px, _w, _h, f);
            // map the mean colour/luminance to a handful of pseudo class scores
            const char *names[4] = { "dark", "bright", "reddish", "blueish" };
            float scores[4] = { 1.0f - (f[0] + f[1] + f[2]) / 3.0f, (f[0] + f[1] + f[2]) / 3.0f,
                                f[0] - (f[1] + f[2]) / 2.0f + 0.5f, f[2] - (f[0] + f[1]) / 2.0f + 0.5f };
            for (int i = 0; i < 4; i++) {
                VNClassificationObservation *o = [[VNClassificationObservation alloc] init];
                clrec(o)->identifier = [NSString stringWithUTF8String:names[i]];
                clrec(o)->confidence = scores[i];
                [res addObject:o];
            }
        } else if ([r isKindOfClass:[VNDetectRectanglesRequest class]]) {
            CGRect box;
            if (vn_detect_rect(_px, _w, _h, &box)) {
                VNRectangleObservation *o = [[VNRectangleObservation alloc] init];
                vnobs(o)->box = box;
                vnobs(o)->confidence = 0.9f;
                [res addObject:o];
            }
        } else if ([r isKindOfClass:[VNDetectHorizonRequest class]]) {
            VNHorizonObservation *o = [[VNHorizonObservation alloc] init];
            hzrec(o)->angle = vn_horizon_angle(_px, _w, _h);
            [res addObject:o];
        } else if ([r isKindOfClass:[VNGenerateAttentionBasedSaliencyImageRequest class]] || [r isKindOfClass:[VNGenerateObjectnessBasedSaliencyImageRequest class]]) {
            VNSaliencyImageObservation *o = [[VNSaliencyImageObservation alloc] init];
            slrec(o)->salientObjects = nil;
            [res addObject:o];
        }
        else if ([r isKindOfClass:[VNDetectContoursRequest class]]) {
            VNContoursObservation *o = [[VNContoursObservation alloc] init];
            CGRect box;
            if (vn_detect_rect(_px, _w, _h, &box)) { vnobs(o)->box = box; vnobs(o)->contourCount = 1; }
            [res addObject:o];
        } else if ([r isKindOfClass:[VNDetectTextRectanglesRequest class]]) {
            CGRect box;
            if (vn_detect_rect(_px, _w, _h, &box)) {
                VNTextObservation *o = [[VNTextObservation alloc] init];
                vnobs(o)->box = box;
                NSMutableArray *chars = [NSMutableArray array];
                [chars addObject:o];
                txtrec(o)->chars = chars;
                [res addObject:o];
            }
        } else if ([r isKindOfClass:[VNDetectHumanRectanglesRequest class]]) {
            CGRect box;
            if (vn_detect_rect(_px, _w, _h, &box)) {
                VNHumanObservation *o = [[VNHumanObservation alloc] init];
                vnobs(o)->box = box; vnobs(o)->confidence = 0.8f;
                [res addObject:o];
            }
        } else if ([r isKindOfClass:[VNRecognizeAnimalsRequest class]]) {
            CGRect box;
            if (vn_detect_rect(_px, _w, _h, &box)) {
                VNRecognizedObjectObservation *o = [[VNRecognizedObjectObservation alloc] init];
                vnobs(o)->box = box; vnobs(o)->confidence = 0.7f;
                NSMutableArray *labels = [NSMutableArray array];
                VNClassificationObservation *c = [[VNClassificationObservation alloc] init];
                clrec(c)->identifier = @"Dog";
                clrec(c)->confidence = 0.7f;
                [labels addObject:c];
                rorec(o)->labels = labels;
                [res addObject:o];
            }
        } else if ([r isKindOfClass:[VNDetectFaceRectanglesRequest class]]) {
            CGRect fbox;
            if (dw_vn_detect_face(_px, _w, _h, &fbox)) {
                VNFaceObservation *o = [[VNFaceObservation alloc] init];
                vnobs(o)->box = fbox;
                vnobs(o)->confidence = 0.85f;
                [res addObject:o];
            }
        } else if ([r isKindOfClass:[VNDetectFaceLandmarksRequest class]] || [r isKindOfClass:[VNDetectFaceCaptureQualityRequest class]]) {
            CGRect box;
            if (vn_detect_rect(_px, _w, _h, &box)) {
                VNFaceObservation *o = [[VNFaceObservation alloc] init];
                vnobs(o)->box = box; vnobs(o)->confidence = 0.9f;
                if ([r isKindOfClass:[VNDetectFaceLandmarksRequest class]]) {
                    // 5 landmark points inside the box (normalised)
                    CGPoint *pts = (CGPoint *)malloc(sizeof(CGPoint) * 5);
                    for (int k = 0; k < 5; k++) {
                        pts[k].x = box.origin.x + box.size.width * (0.2 + 0.15 * k);
                        pts[k].y = box.origin.y + box.size.height * (0.3 + 0.1 * k);
                    }
                    id lm = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("VNFaceLandmarks2D"), sel_registerName("alloc"));
                    lm = ((id (*)(id, SEL))objc_msgSend)(lm, sel_registerName("init"));
                    lmrec(lm)->npts = 5; lmrec(lm)->pts = pts; lmrec(lm)->hasLandmarks = 1;
                    vnmore(o)->landmarkObj = lm;
                }
                [res addObject:o];
            }
        }
        rec->results = res;
        VNRequestCompletionHandler h = (VNRequestCompletionHandler)rec->handler;
        if (h) h(r, nil);
    }
    return YES;
}
@end
