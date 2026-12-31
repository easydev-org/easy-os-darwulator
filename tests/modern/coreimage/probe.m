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
        printf("CI_PROBE_DONE\n");
    }
    return 0;
}
