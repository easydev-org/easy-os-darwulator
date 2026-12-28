#include <stdio.h>
#include <string.h>
#include <ImageIO/ImageIO.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreGraphics/CoreGraphics.h>

int main(void) {
    // 1x1 red PNG (RGBA): built via ImageIO itself from a raw CGImage? Use a
    // tiny known 1x1 PNG (red) bytes.
    static const unsigned char png[] = {
        0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a, 0x00,0x00,0x00,0x0d,0x49,0x48,0x44,0x52,
        0x00,0x00,0x00,0x01,0x00,0x00,0x00,0x01,0x08,0x06,0x00,0x00,0x00,0x1f,0x15,0xc4,0x89,
        0x00,0x00,0x00,0x0d,0x49,0x44,0x41,0x54,0x78,0x9c,0x63,0xf8,0xcf,0xc0,0xf0,0x1f,0x00,
        0x05,0x00,0x01,0xff,0x89,0x99,0x3d,0x1d,0x00,0x00,0x00,0x00,0x49,0x45,0x4e,0x44,0xae,0x42,0x60,0x82
    };
    CFDataRef data = CFDataCreate(NULL, png, sizeof(png));
    CGImageSourceRef src = CGImageSourceCreateWithData(data, NULL);
    printf("src=%d count=%ld\n", src != NULL, (long)CGImageSourceGetCount(src));
    CGImageRef img = CGImageSourceCreateImageAtIndex(src, 0, NULL);
    if (!img) { printf("decode=0\n"); return 0; }
    printf("decode=1 %dx%d\n", (int)CGImageGetWidth(img), (int)CGImageGetHeight(img));
    CFMutableDataRef out = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef dst = CGImageDestinationCreateWithData(out, CFSTR("public.png"), 1, NULL);
    CGImageDestinationAddImage(dst, img, NULL);
    int ok = CGImageDestinationFinalize(dst);
    printf("encode=%d bytes=%ld\n", ok, (long)CFDataGetLength(out));
    return 0;
}
