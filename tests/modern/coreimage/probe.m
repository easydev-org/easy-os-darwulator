// P3.6 CoreImage gate: real RGBA8 pixel pipeline — CIImage from a CGImage,
// CIColorMatrix (channel scale), CIColorControls (brightness/contrast/
// saturation), CIGaussianBlur, CISourceOverCompositing, imageByCroppingToRect,
// imageByApplyingTransform, CIContext createCGImage:fromRect: back to a
// CGImage whose pixels are read through the CoreGraphics accessor.
#import <Foundation/Foundation.h>
#import <CoreImage/CoreImage.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <math.h>

// CGImage pixel read helper: the CGImage class stores pixels; expose a small
// C shim from CoreGraphics? We read back through CGImageGetWidth + a copy
// function exported by CoreGraphics (`_dwCGImageCopyPixels`).
extern const unsigned char *_dwCGImageCopyPixels(void *img, int *outW, int *outH);
extern void *_dwCGImageCreateRGBA(const unsigned char *px, int w, int h);

int main(void) {
    @autoreleasepool {
        // 4x2 source: left 2x2 = red, right 2x2 = blue, all opaque
        unsigned char src[4 * 2 * 4];
        for (int y = 0; y < 2; y++) for (int x = 0; x < 4; x++) {
            unsigned char *p = src + (y * 4 + x) * 4;
            if (x < 2) { p[0] = 255; p[1] = 0; p[2] = 0; p[3] = 255; }
            else { p[0] = 0; p[1] = 0; p[2] = 255; p[3] = 255; }
        }
        void *cg = _dwCGImageCreateRGBA(src, 4, 2);
        CIImage *img = [CIImage imageWithCGImage:cg];
        CGRect ext = img.extent;
        printf("image=extent=%.0fx%.0f\n", ext.size.width, ext.size.height);

        CIContext *ctx = [CIContext context];

        // ---- CIColorMatrix: scale red channel by 0.5 ----
        CIFilter *m = [CIFilter filterWithName:@"CIColorMatrix"];
        [m setValue:img forKey:@"inputImage"];
        [m setValue:[CIVector vectorWithX:0.5 Y:0 Z:0 W:0] forKey:@"inputRVector"];
        CIImage *mo = [m outputImage];
        void *cgm = [ctx createCGImage:mo fromRect:mo.extent];
        int w = 0, h = 0;
        const unsigned char *px = _dwCGImageCopyPixels(cgm, &w, &h);
        printf("matrix=red=%.0f,%.0f,%.0f,%.0f blue=%.0f,%.0f,%.0f,%.0f\n",
               (double)px[0], (double)px[1], (double)px[2], (double)px[3],
               (double)px[3 * 4 + 0], (double)px[3 * 4 + 1], (double)px[3 * 4 + 2], (double)px[3 * 4 + 3]);

        // ---- CIColorControls: saturation 0 -> grayscale ----
        CIFilter *cc = [CIFilter filterWithName:@"CIColorControls"];
        [cc setValue:img forKey:@"inputImage"];
        [cc setValue:@0.0 forKey:@"inputSaturation"];
        CIImage *cco = [cc outputImage];
        void *cgc = [ctx createCGImage:cco fromRect:cco.extent];
        const unsigned char *pc = _dwCGImageCopyPixels(cgc, &w, &h);
        int redGray = pc[0] == pc[1] && pc[1] == pc[2] ? 1 : 0;
        printf("controls=gray=%d red=%.0f blue=%.0f\n", redGray, (double)pc[0], (double)pc[3 * 4 + 2]);

        // ---- brightness +0.5 on red 255 -> stays 255; on blue (0,0,255) -> 128,128,255 ----
        CIFilter *cb = [CIFilter filterWithName:@"CIColorControls"];
        [cb setValue:img forKey:@"inputImage"];
        [cb setValue:@0.5 forKey:@"inputBrightness"];
        CIImage *cbo = [cb outputImage];
        void *cgb = [ctx createCGImage:cbo fromRect:cbo.extent];
        const unsigned char *pb = _dwCGImageCopyPixels(cgb, &w, &h);
        printf("bright=blue=%.0f,%.0f,%.0f\n", (double)pb[3 * 4 + 0], (double)pb[3 * 4 + 1], (double)pb[3 * 4 + 2]);

        // ---- CIGaussianBlur radius 2: red column bleeds into the boundary ----
        CIFilter *bl = [CIFilter filterWithName:@"CIGaussianBlur"];
        [bl setValue:img forKey:@"inputImage"];
        [bl setValue:@2.0 forKey:@"inputRadius"];
        CIImage *blo = [bl outputImage];
        void *cgbl = [ctx createCGImage:blo fromRect:blo.extent];
        const unsigned char *pbl = _dwCGImageCopyPixels(cgbl, &w, &h);
        printf("blur=edge=red%.0f blue%.0f\n", (double)pbl[1 * 4 + 0], (double)pbl[2 * 4 + 2]);

        // ---- crop to the left 2x2 ----
        CIImage *crop = [img imageByCroppingToRect:CGRectMake(0, 0, 2, 2)];
        void *cgcr = [ctx createCGImage:crop fromRect:crop.extent];
        const unsigned char *pcr = _dwCGImageCopyPixels(cgcr, &w, &h);
        printf("crop=size=%dx%d red=%.0f\n", w, h, (double)pcr[0]);

        // ---- transform: scale 2x -> 8x4 ----
        CGAffineTransform t2 = CGAffineTransformMake(2, 0, 0, 2, 0, 0);
        CIImage *tf = [img imageByApplyingTransform:t2];
        void *cgtf = [ctx createCGImage:tf fromRect:tf.extent];
        _dwCGImageCopyPixels(cgtf, &w, &h);
        printf("transform=size=%dx%d\n", w, h);

        // ---- compositing: semi-transparent green over the source ----
        CIImage *green = [CIImage imageWithColor:[CIColor colorWithRed:0 green:1 blue:0 alpha:0.5]];
        CGAffineTransform t42 = CGAffineTransformMake(4, 0, 0, 2, 0, 0);
        CIImage *big = [green imageByApplyingTransform:t42];
        CIImage *comp = [big imageByCompositingOverImage:img];
        void *cgco = [ctx createCGImage:comp fromRect:comp.extent];
        const unsigned char *pco = _dwCGImageCopyPixels(cgco, &w, &h);
        printf("composite=red=%.0f,%.0f,%.0f,%.0f\n", (double)pco[0], (double)pco[1], (double)pco[2], (double)pco[3]);

        // ---- filterWithName unknown -> nil ----
        printf("unknown=%s\n", [CIFilter filterWithName:@"CINotAFilter"] == nil ? "nil" : "some");
        // ---- P3.6: more pixel filters (invert/sepia/exposure/hue/posterize/mono) ----
        CIFilter *fi = [CIFilter filterWithName:@"CIColorInvert"];
        [fi setValue:img forKey:@"inputImage"];
        CIImage *fiOut = [fi outputImage];
        void *cgi = [ctx createCGImage:fiOut fromRect:fiOut.extent];
        const unsigned char *pi = _dwCGImageCopyPixels(cgi, &w, &h);
        printf("invert=red=%.0f,%.0f,%.0f\n", (double)pi[0], (double)pi[1], (double)pi[2]);
        CIFilter *fs = [CIFilter filterWithName:@"CISepiaTone"];
        [fs setValue:img forKey:@"inputImage"];
        [fs setValue:@1.0 forKey:@"inputIntensity"];
        CIImage *fsOut = [fs outputImage];
        void *cgs = [ctx createCGImage:fsOut fromRect:fsOut.extent];
        const unsigned char *ps = _dwCGImageCopyPixels(cgs, &w, &h);
        printf("sepia=red=%.0f,%.0f,%.0f\n", (double)ps[0], (double)ps[1], (double)ps[2]);
        CIFilter *fe = [CIFilter filterWithName:@"CIExposureAdjust"];
        [fe setValue:img forKey:@"inputImage"];
        [fe setValue:@1.0 forKey:@"inputEV"];
        CIImage *feOut = [fe outputImage];
        void *cge = [ctx createCGImage:feOut fromRect:feOut.extent];
        const unsigned char *pe = _dwCGImageCopyPixels(cge, &w, &h);
        printf("exposure=red=%.0f,%.0f,%.0f\n", (double)pe[0], (double)pe[1], (double)pe[2]);
        CIFilter *fh = [CIFilter filterWithName:@"CIHueAdjust"];
        [fh setValue:img forKey:@"inputImage"];
        [fh setValue:@1.5707963 forKey:@"inputAngle"];
        CIImage *fhOut = [fh outputImage];
        void *cgh = [ctx createCGImage:fhOut fromRect:fhOut.extent];
        const unsigned char *ph = _dwCGImageCopyPixels(cgh, &w, &h);
        printf("hue=red=%.0f,%.0f,%.0f\n", (double)ph[0], (double)ph[1], (double)ph[2]);
        CIFilter *fp = [CIFilter filterWithName:@"CIColorPosterize"];
        [fp setValue:img forKey:@"inputImage"];
        [fp setValue:@2.0 forKey:@"inputLevels"];
        CIImage *fpOut = [fp outputImage];
        void *cgp = [ctx createCGImage:fpOut fromRect:fpOut.extent];
        const unsigned char *pp = _dwCGImageCopyPixels(cgp, &w, &h);
        printf("posterize=red=%.0f,%.0f,%.0f\n", (double)pp[0], (double)pp[1], (double)pp[2]);
        CIFilter *fm = [CIFilter filterWithName:@"CIColorMonochrome"];
        [fm setValue:img forKey:@"inputImage"];
        [fm setValue:@1.0 forKey:@"inputIntensity"];
        CIImage *fmOut = [fm outputImage];
        void *cgmo = [ctx createCGImage:fmOut fromRect:fmOut.extent];
        const unsigned char *pm = _dwCGImageCopyPixels(cgmo, &w, &h);
        printf("mono=red=%.0f,%.0f,%.0f\n", (double)pm[0], (double)pm[1], (double)pm[2]);
        // ---- P3.6: CIContext writePNGRepresentationOfImage / writeJPEGRepresentationOfImage ----
        {
            const char *outP = getenv("DW_CI_OUT");
            if (!outP) outP = "/tmp/dw_ci_probe";
            char png[1024], jpg[1024];
            snprintf(png, sizeof png, "%s.png", outP);
            snprintf(jpg, sizeof jpg, "%s.jpg", outP);
            NSError *we = nil;
            BOOL okP = [ctx writePNGRepresentationOfImage:img toURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:png]] format:0 colorSpace:NULL options:nil error:&we];
            BOOL okJ = [ctx writeJPEGRepresentationOfImage:img toURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:jpg]] colorSpace:NULL options:nil error:&we];
            NSData *pd = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:png]];
            NSData *jd = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:jpg]];
            const unsigned char *pp = (const unsigned char *)[pd bytes];
            const unsigned char *jp = (const unsigned char *)[jd bytes];
            printf("write=png=%d magic=%d bytes=%d jpeg=%d magicj=%d\n", okP ? 1 : 0,
                   pd && pd.length > 8 && pp[0] == 0x89 && pp[1] == 'P' ? 1 : 0, (int)pd.length,
                   okJ ? 1 : 0, jd && jd.length > 2 && jp[0] == 0xFF && jp[1] == 0xD8 ? 1 : 0);
        }
        // ---- P3.6: more CIImage initializers/methods (initWithCGImage:, orientation, alpha, clamping, blur) ----
        {
            CIImage *ci2 = [[CIImage alloc] initWithCGImage:cg];
            printf("init=%.0fx%.0f\n", ci2.extent.size.width, ci2.extent.size.height);
            CIImage *rot = [ci2 imageByApplyingOrientation:6];
            printf("orient=%.0fx%.0f\n", rot.extent.size.width, rot.extent.size.height);
            CIImage *pre = [ci2 imageByPremultiplyingAlpha];
            CIImage *unp = [pre imageByUnpremultiplyingAlpha];
            printf("alpha=%.0fx%.0f\n", unp.extent.size.width, unp.extent.size.height);
            CIImage *cl = [ci2 imageByClampingToExtent];
            CIImage *bl = [cl imageByApplyingGaussianBlurWithSigma:2.0];
            printf("clampblur=%.0fx%.0f\n", bl.extent.size.width, bl.extent.size.height);
            CIImage *col = [[CIImage alloc] initWithColor:[CIColor colorWithRed:0 green:1 blue:0 alpha:1]];
            printf("initcolor=%.0fx%.0f\n", col.extent.size.width, col.extent.size.height);
        }
        printf("CI_PROBE_DONE\n");
    }
    return 0;
}
