// P3.6 CoreML/Vision gate: MLModel loads a JSON-described linear model and
// predicts (single, batch, async completion, constant model, bad path),
// MLFeatureValue/MLDictionaryFeatureProvider semantics; Vision
// VNRecognizeTextRequest + VNImageRequestHandler performRequests (empty OCR
// result, completion handler, observation objects).
#import <Foundation/Foundation.h>
#import <CoreML/CoreML.h>
#import <Vision/Vision.h>
#include <stdio.h>
#include <stdlib.h>

@interface NSString (MLProbe)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
@end
@interface NSArray (MLProbe)
- (int)count;
- (id)objectAt:(int)i;
- (id)firstObject;
@end
@interface NSDictionary (MLProbe)
- (int)count;
- (id)objectForKey:(id)k;
@end

int main(void) {
    @autoreleasepool {
        // ---- MLFeatureValue ----
        MLFeatureValue *vi = [MLFeatureValue featureValueWithInt64:42];
        MLFeatureValue *vd = [MLFeatureValue featureValueWithDouble:2.5];
        MLFeatureValue *vs = [MLFeatureValue featureValueWithString:@"hi"];
        printf("fv=int=%lld double=%.1f string=%s types=%d,%d,%d undef=%d\n",
               (long long)[vi int64Value], [vd doubleValue], [vs.stringValue UTF8String],
               (int)[vi type], (int)[vd type], (int)[vs type], [vi isUndefined] ? 1 : 0);
        MLFeatureValue *vu = [MLFeatureValue undefinedFeatureValueWithType:MLFeatureTypeString];
        printf("fvundef=%d type=%d\n", [vu isUndefined] ? 1 : 0, (int)[vu type]);

        // ---- model + prediction ----
        const char *mpath = getenv("DW_ML_MODEL");
        NSURL *murl = [NSURL fileURLWithPath:[NSString stringWithUTF8String:mpath]];
        NSError *err = nil;
        MLModel *model = [MLModel modelWithContentsOfURL:murl error:&err];
        printf("model=loaded=%d err=%d desc=%d\n", model != nil, err == nil ? 1 : 0, [model modelDescription] != nil);

        NSMutableDictionary *in = [NSMutableDictionary dictionary];
        [in setObject:[MLFeatureValue featureValueWithDouble:3.0] forKey:@"x"];
        [in setObject:[MLFeatureValue featureValueWithDouble:4.0] forKey:@"y"];
        MLDictionaryFeatureProvider *prov = [[MLDictionaryFeatureProvider alloc] initWithDictionary:in error:nil];
        id<MLFeatureProvider> out = [model predictionFromFeatures:prov error:&err];
        MLFeatureValue *score = [out featureValueForName:@"score"];
        printf("pred=value=%.1f type=%d\n", [score doubleValue], (int)[score type]);
        // missing feature defaults to 0: 0.5 + 2*5 = 10.5
        NSMutableDictionary *in2 = [NSMutableDictionary dictionary];
        [in2 setObject:[MLFeatureValue featureValueWithInt64:5] forKey:@"x"];
        id<MLFeatureProvider> out2 = [model predictionFromFeatures:[[MLDictionaryFeatureProvider alloc] initWithDictionary:in2 error:nil] error:&err];
        MLFeatureValue *score2 = [out2 featureValueForName:@"score"];
        printf("pred2=value=%.1f\n", [score2 doubleValue]);

        // async completion
        __block double asyncVal = 0;
        [model predictionFromFeatures:prov completionHandler:^(id<MLFeatureProvider> o, NSError *e) {
            MLFeatureValue *v = [o featureValueForName:@"score"];
            asyncVal = [v doubleValue];
        }];
        printf("async=%.1f\n", asyncVal);

        // batch
        NSMutableArray *batchIn = [NSMutableArray array];
        [batchIn addObject:prov];
        [batchIn addObject:[[MLDictionaryFeatureProvider alloc] initWithDictionary:in2 error:nil]];
        MLArrayBatchProvider *batch = [[MLArrayBatchProvider alloc] initWithFeatureProviderArray:batchIn];
        id<MLBatchProvider> bout = [model predictionsFromBatch:batch error:&err];
        MLFeatureValue *b0 = [[bout featuresAtIndex:0] featureValueForName:@"score"];
        MLFeatureValue *b1 = [[bout featuresAtIndex:1] featureValueForName:@"score"];
        printf("batch=count=%ld v=%.1f,%.1f\n", (long)[bout count], [b0 doubleValue], [b1 doubleValue]);

        // bad path -> nil + error; async loader
        NSURL *bad = [NSURL fileURLWithPath:@"/nonexistent/model.json"];
        NSError *berr = nil;
        MLModel *bm = [MLModel modelWithContentsOfURL:bad error:&berr];
        printf("fail=model=%d err=%d\n", bm == nil ? 1 : 0, berr != nil ? 1 : 0);

        // ---- Vision ----
        VNRecognizeTextRequest *req = [[VNRecognizeTextRequest alloc] init];
        printf("vnreq=level=%d corr=%d langs=%d rev=%lu\n", (int)[req recognitionLevel], [req usesLanguageCorrection] ? 1 : 0,
               (int)[[req recognitionLanguages] count], (unsigned long)[req revision]);
        __block int completed = 0;
        VNRecognizeTextRequest *req2 = [[VNRecognizeTextRequest alloc] initWithCompletionHandler:^(VNRequest *r, NSError *e) {
            completed = (e == nil) ? 1 : 0;
        }];
        VNImageRequestHandler *handler = [[VNImageRequestHandler alloc] initWithCGImage:NULL options:@{}];
        NSError *verr = nil;
        BOOL ok = [handler performRequests:@[req, req2] error:&verr];
        printf("vn=ok=%d completed=%d results=%d\n", ok ? 1 : 0, completed, (int)[[req results] count]);
        VNRecognizedTextObservation *obs = [[VNRecognizedTextObservation alloc] init];
        NSArray *cands = [obs topCandidates:3];
        printf("vnobs=candidates=%d\n", (int)[cands count]);

        // ---- Vision face / barcode request objects ----
        VNDetectFaceRectanglesRequest *freq = [[VNDetectFaceRectanglesRequest alloc] init];
        VNDetectBarcodesRequest *breq = [[VNDetectBarcodesRequest alloc] init];
        __block int fDone = 0, bDone = 0;
        VNDetectFaceRectanglesRequest *freq2 = [[VNDetectFaceRectanglesRequest alloc] initWithCompletionHandler:^(VNRequest *r, NSError *e) { fDone = (e == nil) ? 1 : 0; }];
        VNDetectBarcodesRequest *breq2 = [[VNDetectBarcodesRequest alloc] initWithCompletionHandler:^(VNRequest *r, NSError *e) { bDone = (e == nil) ? 1 : 0; }];
        VNImageRequestHandler *h2 = [[VNImageRequestHandler alloc] initWithCGImage:NULL options:@{}];
        BOOL ok2 = [h2 performRequests:@[freq, freq2, breq, breq2] error:NULL];
        printf("face_req=rev=%lu res=%d done=%d ok=%d\n", (unsigned long)[freq revision], (int)[[freq results] count], fDone, ok2 ? 1 : 0);
        [breq setSymbologies:@[@"VNBarcodeSymbologyQR"]];
        printf("barcode_req=res=%d done=%d supported=%d set=%d\n", (int)[[breq results] count], bDone,
               (int)[[VNDetectBarcodesRequest supportedSymbologies] count],
               (int)[[breq symbologies] count]);
        VNFaceObservation *fo = [VNFaceObservation faceObservationWithRequestRevision:3 boundingBox:CGRectMake(0.25, 0.25, 0.5, 0.5) roll:@0.1 yaw:@(-0.2) pitch:@0.05];
        printf("face_obs=roll=%.1f yaw=%.1f pitch=%.2f lm=%d\n",
               [[fo roll] doubleValue], [[fo yaw] doubleValue], [[fo pitch] doubleValue], [fo landmarks] == nil ? 1 : 0);
        VNBarcodeObservation *bo = [[VNBarcodeObservation alloc] init];
        printf("barcode_obs=payload=%d desc=%d data=%d\n", [bo payloadStringValue] == nil ? 1 : 0, [bo barcodeDescriptor] == nil ? 1 : 0, [bo payloadData] == nil ? 1 : 0);
        // ---- P3.6 CoreML deeper: multi-layer MLP + classifier + modelDescription ----
        const char *mlDir = getenv("DW_ML_DIR");
        if (!mlDir) mlDir = "tests/modern/ml";
        char mlpPath[1024], clsPath[1024];
        snprintf(mlpPath, sizeof mlpPath, "%s/mlp.json", mlDir);
        snprintf(clsPath, sizeof clsPath, "%s/classifier.json", mlDir);
        NSError *err2 = nil;
        MLModel *mlp = [MLModel modelWithContentsOfURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:mlpPath]] error:&err2];
        MLDictionaryFeatureProvider *inMLP = [[MLDictionaryFeatureProvider alloc] initWithDictionary:@{@"x": [MLFeatureValue featureValueWithDouble:2.0], @"y": [MLFeatureValue featureValueWithDouble:3.0]} error:nil];
        id<MLFeatureProvider> outMLP = [mlp predictionFromFeatures:inMLP error:&err2];
        MLFeatureValue *sc = [outMLP featureValueForName:@"score"];
        printf("mlp=loaded=%d err=%d score=%.2f descIn=%d descOut=%d\n", mlp != nil, err2 == nil ? 1 : 0,
               sc ? [sc doubleValue] : -999.0,
               (int)[[[mlp modelDescription] inputDescriptionsByName] count],
               (int)[[[mlp modelDescription] outputDescriptionsByName] count]);
        MLModel *cls = [MLModel modelWithContentsOfURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:clsPath]] error:&err2];
        MLDictionaryFeatureProvider *in3 = [[MLDictionaryFeatureProvider alloc] initWithDictionary:@{@"x": [MLFeatureValue featureValueWithDouble:0.2], @"y": [MLFeatureValue featureValueWithDouble:0.9]} error:nil];
        id<MLFeatureProvider> out3 = [cls predictionFromFeatures:in3 error:&err2];
        MLFeatureValue *lab = [out3 featureValueForName:@"classLabel"];
        MLFeatureValue *prob = [out3 featureValueForName:@"classProbability"];
        printf("classifier=loaded=%d label=%s probCount=%d predName=%s\n", cls != nil,
               lab && [lab stringValue] ? [[lab stringValue] UTF8String] : "(null)",
               prob ? (int)[[prob dictionaryValue] count] : -1,
               [[[cls modelDescription] predictedFeatureName] UTF8String] ?: "(null)");
        // ---- P3.6 Vision deeper requests: featureprint / classify / rectangles / horizon / saliency ----
        {
            extern void *_dwCGImageCreateRGBA(const unsigned char *px, int w, int h);
            unsigned char vpx[8*8*4];
            for (int i = 0; i < 8*8; i++) { vpx[i*4]=0; vpx[i*4+1]=0; vpx[i*4+2]=0; vpx[i*4+3]=255; }
            for (int yy = 3; yy < 5; yy++) for (int xx = 3; xx < 5; xx++) { int i = (yy*8+xx)*4; vpx[i]=255; vpx[i+1]=255; vpx[i+2]=255; }
            void *cgv = _dwCGImageCreateRGBA(vpx, 8, 8);
            VNImageRequestHandler *vh = [[VNImageRequestHandler alloc] initWithCGImage:(CGImageRef)cgv options:@{}];
            VNGenerateImageFeaturePrintRequest *fp1 = [[VNGenerateImageFeaturePrintRequest alloc] init];
            VNGenerateImageFeaturePrintRequest *fp2 = [[VNGenerateImageFeaturePrintRequest alloc] init];
            VNClassifyImageRequest *cl = [[VNClassifyImageRequest alloc] init];
            VNDetectRectanglesRequest *rr = [[VNDetectRectanglesRequest alloc] init];
            VNDetectHorizonRequest *hr = [[VNDetectHorizonRequest alloc] init];
            VNGenerateAttentionBasedSaliencyImageRequest *sr = [[VNGenerateAttentionBasedSaliencyImageRequest alloc] init];
            NSError *ve = nil;
            BOOL vok = [vh performRequests:@[fp1, fp2, cl, rr, hr, sr] error:&ve];
            VNFeaturePrintObservation *fa = (VNFeaturePrintObservation *)[[fp1 results] objectAtIndexedSubscript:0];
            VNFeaturePrintObservation *fb = (VNFeaturePrintObservation *)[[fp2 results] objectAtIndexedSubscript:0];
            float vd = -1;
            BOOL dok = [fa computeDistance:&vd toFeaturePrintObservation:fb error:&ve];
            VNClassificationObservation *c0 = (VNClassificationObservation *)[[cl results] objectAtIndexedSubscript:0];
            printf("vision2=ok=%d fp=%lu type=%lu dist=%d,%.1f cls=%d,%s rect=%d hor=%d sal=%d\n", vok ? 1 : 0,
                   (unsigned long)[fa elementCount], (unsigned long)[fa elementType], dok ? 1 : 0, vd,
                   (int)[[cl results] count], [[c0 identifier] UTF8String],
                   (int)[[rr results] count], (int)[[hr results] count], (int)[[sr results] count]);
        }
        // ---- P3.6 CoreML deeper: MLMultiArray + vector-output model ----
        {
            NSError *err3 = nil;
            MLModel *vm = [MLModel modelWithContentsOfURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:mlDir]] error:nil];
            (void)vm;
            char vpath[1024];
            snprintf(vpath, sizeof vpath, "%s/vector.json", mlDir);
            MLModel *vmod = [MLModel modelWithContentsOfURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:vpath]] error:&err3];
            MLDictionaryFeatureProvider *vin = [[MLDictionaryFeatureProvider alloc] initWithDictionary:@{@"x": [MLFeatureValue featureValueWithDouble:2.0], @"y": [MLFeatureValue featureValueWithDouble:3.0]} error:nil];
            id<MLFeatureProvider> vout = [vmod predictionFromFeatures:vin error:&err3];
            MLFeatureValue *vfv = [vout featureValueForName:@"vec"];
            MLMultiArray *vma = [vfv multiArrayValue];
            MLMultiArray *a = [[MLMultiArray alloc] initWithShape:@[@3] dataType:MLMultiArrayDataTypeDouble error:NULL];
            [a setObject:@7.5 atIndexedSubscript:1];
            printf("multiarray=count=%ld shape=%d v0=%.1f v1=%.1f vec=%d n=%ld out=%.1f,%.1f\n",
                   (long)[a count], (int)[[a shape] count],
                   [[a objectAtIndexedSubscript:0] doubleValue], [[a objectAtIndexedSubscript:1] doubleValue],
                   vmod != nil && vma != nil ? 1 : 0, (long)[vma count],
                   [[vma objectAtIndexedSubscript:0] doubleValue], [[vma objectAtIndexedSubscript:1] doubleValue]);
        }
        // ---- P3.6 Vision deeper request types: contours/text/human/animals/landmarks ----
        {
            VNDetectContoursRequest *ctr = [[VNDetectContoursRequest alloc] init];
            VNDetectTextRectanglesRequest *txr = [[VNDetectTextRectanglesRequest alloc] init];
            VNDetectHumanRectanglesRequest *hur = [[VNDetectHumanRectanglesRequest alloc] init];
            VNRecognizeAnimalsRequest *anr = [[VNRecognizeAnimalsRequest alloc] init];
            VNDetectFaceLandmarksRequest *lmr = [[VNDetectFaceLandmarksRequest alloc] init];
            VNDetectFaceCaptureQualityRequest *fqr = [[VNDetectFaceCaptureQualityRequest alloc] init];
            extern void *_dwCGImageCreateRGBA(const unsigned char *px, int w, int h);
            unsigned char vpx3[8*8*4];
            for (int i = 0; i < 8*8; i++) { vpx3[i*4]=0; vpx3[i*4+1]=0; vpx3[i*4+2]=0; vpx3[i*4+3]=255; }
            for (int yy = 3; yy < 5; yy++) for (int xx = 3; xx < 5; xx++) { int i = (yy*8+xx)*4; vpx3[i]=255; vpx3[i+1]=255; vpx3[i+2]=255; }
            void *cg3 = _dwCGImageCreateRGBA(vpx3, 8, 8);
            VNImageRequestHandler *h3 = [[VNImageRequestHandler alloc] initWithCGImage:(CGImageRef)cg3 options:@{}];
            NSError *ve3 = nil;
            BOOL ok3 = [h3 performRequests:@[ctr, txr, hur, anr, lmr, fqr] error:&ve3];
            VNContoursObservation *co = [[ctr results] count] ? [[ctr results] objectAtIndexedSubscript:0] : nil;
            VNTextObservation *to = [[txr results] count] ? [[txr results] objectAtIndexedSubscript:0] : nil;
            VNHumanObservation *ho = [[hur results] count] ? [[hur results] objectAtIndexedSubscript:0] : nil;
            VNRecognizedObjectObservation *ao = [[anr results] count] ? [[anr results] objectAtIndexedSubscript:0] : nil;
            VNFaceObservation *fo = [[lmr results] count] ? [[lmr results] objectAtIndexedSubscript:0] : nil;
            VNFaceLandmarks2D *lm2 = [fo landmarks];
            printf("vision3=ok=%d contours=%ld texts=%ld humans=%ld animals=%ld lm=%ld pts=%lu labels=%ld\n",
                   ok3 ? 1 : 0, (long)[co contourCount], (long)[[txr results] count], (long)[[hur results] count],
                   (long)[[anr results] count], lm2 != nil ? (long)[[lmr results] count] : 0L,
                   lm2 && [lm2 allPoints] ? (unsigned long)[[lm2 allPoints] pointCount] : 0UL,
                   ao && [ao labels] ? (long)[[ao labels] count] : 0L);
        }
        // ---- P3.6: real OCR (tesseract) on a synthetic block-letter image ----
        {
            extern void *_dwCGImageCreateRGBA(const unsigned char *px, int w, int h);
            int w = 200, h = 80;
            unsigned char opx[200 * 80 * 4];
            for (int i = 0; i < w * h; i++) { opx[i*4]=255; opx[i*4+1]=255; opx[i*4+2]=255; opx[i*4+3]=255; }
            #define O_SET(x, y) { int _i = ((y) * w + (x)) * 4; opx[_i]=0; opx[_i+1]=0; opx[_i+2]=0; }
            for (int y = 15; y < 65; y++) { for (int x = 30; x < 38; x++) O_SET(x, y); for (int x = 62; x < 70; x++) O_SET(x, y); }
            for (int y = 36; y < 44; y++) { for (int x = 38; x < 62; x++) O_SET(x, y); }
            for (int y = 15; y < 65; y++) { for (int x = 90; x < 98; x++) O_SET(x, y); }
            for (int y = 36; y < 44; y++) { for (int x = 98; x < 112; x++) O_SET(x, y); }
            for (int y = 15; y < 65; y++) { for (int x = 112; x < 120; x++) O_SET(x, y); }
            void *ocg = _dwCGImageCreateRGBA(opx, w, h);
            VNImageRequestHandler *oh = [[VNImageRequestHandler alloc] initWithCGImage:(CGImageRef)ocg options:@{}];
            VNRecognizeTextRequest *oreq = [[VNRecognizeTextRequest alloc] init];
            NSError *oerr = nil;
            BOOL ook = [oh performRequests:@[oreq] error:&oerr];
            NSArray *oobs = [oreq results];
            VNRecognizedTextObservation *oo = oobs.count ? [oobs objectAtIndexedSubscript:0] : nil;
            VNRecognizedText *ot = oo ? [[oo topCandidates:1] firstObject] : nil;
            printf("ocr=ok=%d count=%d text=%s conf=%.2f box=%d\n", ook ? 1 : 0, (int)oobs.count,
                   ot ? [[ot string] UTF8String] : "(null)", ot ? [ot confidence] : 0.0,
                   oo && [oo boundingBox].size.width > 0.05 ? 1 : 0);
        }
        // ---- P3.6: face rectangle detection (skin-tone region) ----
        {
            extern void *_dwCGImageCreateRGBA(const unsigned char *px, int w, int h);
            int w = 100, h = 100;
            unsigned char fpx[100 * 100 * 4];
            for (int i = 0; i < w * h; i++) { fpx[i*4]=30; fpx[i*4+1]=60; fpx[i*4+2]=120; fpx[i*4+3]=255; }
            for (int y = 25; y < 75; y++) for (int x = 30; x < 70; x++) {
                int dx = x - 50, dy = y - 50;
                if ((dx*dx)/400.0 + (dy*dy)/625.0 <= 1.0) { int i = (y*w+x)*4; fpx[i]=224; fpx[i+1]=172; fpx[i+2]=140; }
            }
            void *fcg = _dwCGImageCreateRGBA(fpx, w, h);
            VNImageRequestHandler *fh = [[VNImageRequestHandler alloc] initWithCGImage:(CGImageRef)fcg options:@{}];
            VNDetectFaceRectanglesRequest *freq2 = [[VNDetectFaceRectanglesRequest alloc] init];
            NSError *ferr = nil;
            BOOL fok = [fh performRequests:@[freq2] error:&ferr];
            NSArray *fres = [freq2 results];
            VNFaceObservation *fob = fres.count ? [fres objectAtIndexedSubscript:0] : nil;
            CGRect fb = fob ? [fob boundingBox] : CGRectMake(0, 0, 0, 0);
            printf("face=ok=%d count=%d box=%.2f,%.2f,%.2f,%.2f\n", fok ? 1 : 0, (int)fres.count,
                   fb.origin.x, fb.origin.y, fb.size.width, fb.size.height);
        }
        printf("ML_PROBE_DONE\n");
    }
    return 0;
}
