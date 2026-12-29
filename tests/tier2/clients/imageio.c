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

    // 2x2 red JPEG produced with libjpeg-turbo (baseline, SOF0).
    static const unsigned char jpg[] = {255,216,255,224,0,16,74,70,73,70,0,1,1,0,0,1,0,1,0,0,255,219,0,67,0,3,2,2,3,2,2,3,3,3,3,4,3,3,4,5,8,5,5,4,4,5,10,7,7,6,8,12,10,12,12,11,10,11,11,13,14,18,16,13,14,17,14,11,11,16,22,16,17,19,20,21,21,21,12,15,23,24,22,20,24,18,20,21,20,255,219,0,67,1,3,4,4,5,4,5,9,5,5,9,20,13,11,13,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,20,255,192,0,17,8,0,2,0,2,3,1,34,0,2,17,1,3,17,1,255,196,0,31,0,0,1,5,1,1,1,1,1,1,0,0,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,255,196,0,181,16,0,2,1,3,3,2,4,3,5,5,4,4,0,0,1,125,1,2,3,0,4,17,5,18,33,49,65,6,19,81,97,7,34,113,20,50,129,145,161,8,35,66,177,193,21,82,209,240,36,51,98,114,130,9,10,22,23,24,25,26,37,38,39,40,41,42,52,53,54,55,56,57,58,67,68,69,70,71,72,73,74,83,84,85,86,87,88,89,90,99,100,101,102,103,104,105,106,115,116,117,118,119,120,121,122,131,132,133,134,135,136,137,138,146,147,148,149,150,151,152,153,154,162,163,164,165,166,167,168,169,170,178,179,180,181,182,183,184,185,186,194,195,196,197,198,199,200,201,202,210,211,212,213,214,215,216,217,218,225,226,227,228,229,230,231,232,233,234,241,242,243,244,245,246,247,248,249,250,255,196,0,31,1,0,3,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,1,2,3,4,5,6,7,8,9,10,11,255,196,0,181,17,0,2,1,2,4,4,3,4,7,5,4,4,0,1,2,119,0,1,2,3,17,4,5,33,49,6,18,65,81,7,97,113,19,34,50,129,8,20,66,145,161,177,193,9,35,51,82,240,21,98,114,209,10,22,36,52,225,37,241,23,24,25,26,38,39,40,41,42,53,54,55,56,57,58,67,68,69,70,71,72,73,74,83,84,85,86,87,88,89,90,99,100,101,102,103,104,105,106,115,116,117,118,119,120,121,122,130,131,132,133,134,135,136,137,138,146,147,148,149,150,151,152,153,154,162,163,164,165,166,167,168,169,170,178,179,180,181,182,183,184,185,186,194,195,196,197,198,199,200,201,202,210,211,212,213,214,215,216,217,218,226,227,228,229,230,231,232,233,234,242,243,244,245,246,247,248,249,250,255,218,0,12,3,1,0,2,17,3,17,0,63,0,249,210,138,40,175,195,15,245,76,255,217};
    CFDataRef jdata = CFDataCreate(NULL, jpg, sizeof(jpg));
    CGImageSourceRef jsrc = CGImageSourceCreateWithData(jdata, NULL);
    CGImageRef jimg = jsrc ? CGImageSourceCreateImageAtIndex(jsrc, 0, NULL) : NULL;
    if (jimg) printf("jpeg=1 %dx%d\n", (int)CGImageGetWidth(jimg), (int)CGImageGetHeight(jimg));
    else printf("jpeg=0\n");

    // 2x2 red lossless WebP (RFC 9649 VP8L).
    static const unsigned char webp[] = {82,73,70,70,28,0,0,0,87,69,66,80,86,80,56,76,15,0,0,0,47,1,64,0,0,7,16,253,143,254,7,34,162,255,1,0};
    CFDataRef wdata = CFDataCreate(NULL, webp, sizeof(webp));
    CGImageSourceRef wsrc = CGImageSourceCreateWithData(wdata, NULL);
    CGImageRef wimg = wsrc ? CGImageSourceCreateImageAtIndex(wsrc, 0, NULL) : NULL;
    if (wimg) printf("webp=1 %dx%d\n", (int)CGImageGetWidth(wimg), (int)CGImageGetHeight(wimg));
    else printf("webp=0\n");

    // 2x2 red GIF (GIF89a, 8-bit LZW).
    static const unsigned char gif[] = {71,73,70,56,57,97,2,0,2,0,129,0,0,255,0,0,0,255,0,0,0,255,255,255,255,44,0,0,0,0,2,0,2,0,0,7,6,128,0,0,0,0,129,0,59};
    CFDataRef gdata = CFDataCreate(NULL, gif, sizeof(gif));
    CGImageSourceRef gsrc = CGImageSourceCreateWithData(gdata, NULL);
    CGImageRef gimg = gsrc ? CGImageSourceCreateImageAtIndex(gsrc, 0, NULL) : NULL;
    if (gimg) printf("gif=1 %dx%d\n", (int)CGImageGetWidth(gimg), (int)CGImageGetHeight(gimg));
    else printf("gif=0\n");
    return 0;
}
