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
typedef struct { id obj; CGRect box; float confidence; id text; } VNObsRec;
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

// ---- VNImageRequestHandler -------------------------------------------------
@implementation VNImageRequestHandler {
    id _image;
}
- (instancetype)init { self = [super init]; return self; }
- (instancetype)initWithCGImage:(CGImageRef)image options:(NSDictionary *)options { (void)options; self = [super init]; if (self) _image = (__bridge id)image; return self; }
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
        rec->results = [NSArray array];
        VNRequestCompletionHandler h = (VNRequestCompletionHandler)rec->handler;
        if (h) h(r, nil);
    }
    return YES;
}
@end
