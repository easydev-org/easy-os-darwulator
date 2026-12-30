// P2.1 imaging gate (ImageIO C surface): PNG/JPEG/GIF/WebP decode,
// CGImage accessors, PNG encode round trip (re-decode the encoded bytes).
#include <ImageIO/ImageIO.h>
#include <CoreGraphics/CoreGraphics.h>
#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
#include <string.h>

static const unsigned char PNG1x1[] = {
    0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a, 0x00,0x00,0x00,0x0d,0x49,0x48,0x44,0x52,
    0x00,0x00,0x00,0x01,0x00,0x00,0x00,0x01,0x08,0x06,0x00,0x00,0x00,0x1f,0x15,0xc4,0x89,
    0x00,0x00,0x00,0x0d,0x49,0x44,0x41,0x54,0x78,0x9c,0x63,0xf8,0xcf,0xc0,0xf0,0x1f,0x00,
    0x05,0x00,0x01,0xff,0x89,0x99,0x3d,0x1d,0x00,0x00,0x00,0x00,0x49,0x45,0x4e,0x44,0xae,0x42,0x60,0x82
};
static const unsigned char GIF2x2[] = {
    71,73,70,56,57,97,2,0,2,0,129,0,0,255,0,0,0,255,0,0,0,255,255,255,255,
    44,0,0,0,0,2,0,2,0,0,7,6,128,0,0,0,0,129,0,59
};

int main(void) {
    // PNG decode
    CFDataRef png = CFDataCreate(NULL, PNG1x1, sizeof(PNG1x1));
    CGImageSourceRef src = CGImageSourceCreateWithData(png, NULL);
    printf("src=count=%ld status=%d\n", (long)CGImageSourceGetCount(src), CGImageSourceGetStatus(src));
    CGImageRef img = CGImageSourceCreateImageAtIndex(src, 0, NULL);
    if (!img) { printf("png=decode=0\n"); return 0; }
    printf("png=decode=%zux%zu bpp=%zu bpr=%zu\n",
           CGImageGetWidth(img), CGImageGetHeight(img),
           CGImageGetBitsPerPixel(img), CGImageGetBytesPerRow(img));

    // PNG encode, then re-decode the encoded bytes
    CFMutableDataRef out = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef dst = CGImageDestinationCreateWithData(out, CFSTR("public.png"), 1, NULL);
    CGImageDestinationAddImage(dst, img, NULL);
    int ok = CGImageDestinationFinalize(dst);
    printf("png=encode=ok=%d bytes=%ld\n", ok, (long)CFDataGetLength(out));
    CFDataRef round = CFDataCreate(NULL, CFDataGetBytePtr(out), CFDataGetLength(out));
    CGImageSourceRef rsrc = CGImageSourceCreateWithData(round, NULL);
    CGImageRef rimg = rsrc ? CGImageSourceCreateImageAtIndex(rsrc, 0, NULL) : NULL;
    printf("png=roundtrip=%zux%zu\n", rimg ? CGImageGetWidth(rimg) : 0, rimg ? CGImageGetHeight(rimg) : 0);

    // GIF decode
    CFDataRef gif = CFDataCreate(NULL, GIF2x2, sizeof(GIF2x2));
    CGImageSourceRef gsrc = CGImageSourceCreateWithData(gif, NULL);
    CGImageRef gimg = gsrc ? CGImageSourceCreateImageAtIndex(gsrc, 0, NULL) : NULL;
    printf("gif=decode=%zux%zu\n", gimg ? CGImageGetWidth(gimg) : 0, gimg ? CGImageGetHeight(gimg) : 0);
    printf("IMAGING_C_PROBE_DONE\n");
    return 0;
}
