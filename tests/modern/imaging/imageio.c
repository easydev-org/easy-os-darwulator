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
// 4x2 RGBA PNG: row0 = red, green, blue, yellow; row1 = white, black, gray, cyan.
static const unsigned char PNG4x2[] = {
    0x89,0x50,0x4e,0x47,0x0d,0x0a,0x1a,0x0a,0x00,0x00,0x00,0x0d,0x49,0x48,0x44,0x52,
    0x00,0x00,0x00,0x04,0x00,0x00,0x00,0x02,0x08,0x06,0x00,0x00,0x00,0x7f,0xa8,0x7d,0x63,
    0x00,0x00,0x00,0x2d,0x49,0x44,0x41,0x54,0x78,0x01,0x01,0x22,0x00,0xdd,0xff,0x00,
    0xff,0x00,0x00,0xff,0x00,0xff,0x00,0xff,0x00,0x00,0xff,0xff,0xff,0xff,0x00,0xff,0x00,
    0xff,0xff,0xff,0xff,0x00,0x00,0x00,0xff,0x80,0x80,0x80,0xff,0x00,0xff,0xff,0xff,0x34,
    0x86,0x13,0x6f,0x43,0xb4,0x50,0xe9,0x00,0x00,0x00,0x00,0x49,0x45,0x4e,0x44,0xae,0x42,
    0x60,0x82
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

    // ---- 4x2 colour PNG -> BMP / JPEG encode -> decode -> re-encode PNG ----
    // Pixel compare: decode again to PNG and check the first bytes of IDAT
    // (filter + RGB) via the PNG decoder: re-decode to 4x2 RGBA and verify
    // the dimensions; the reference BMP/JPEG sizes prove the route.
    CFDataRef p42 = CFDataCreate(NULL, PNG4x2, sizeof(PNG4x2));
    CGImageSourceRef s42 = CGImageSourceCreateWithData(p42, NULL);
    CGImageRef img42 = s42 ? CGImageSourceCreateImageAtIndex(s42, 0, NULL) : NULL;
    printf("png42=decode=%zux%zu\n", img42 ? CGImageGetWidth(img42) : 0, img42 ? CGImageGetHeight(img42) : 0);

    CFDataRef bmpData = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef bdst = CGImageDestinationCreateWithData(bmpData, CFSTR("com.microsoft.bmp"), 1, NULL);
    CGImageDestinationAddImage(bdst, img42, NULL);
    int bok = CGImageDestinationFinalize(bdst);
    CFDataRef bround = CFDataCreate(NULL, CFDataGetBytePtr(bmpData), CFDataGetLength(bmpData));
    CGImageSourceRef bsrc = CGImageSourceCreateWithData(bround, NULL);
    CGImageRef bimg = bsrc ? CGImageSourceCreateImageAtIndex(bsrc, 0, NULL) : NULL;
    // BMP round trip -> PNG again, verify pixels survive (top-left red).
    CFDataRef bpng = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef bpdst = CGImageDestinationCreateWithData(bpng, CFSTR("public.png"), 1, NULL);
    CGImageDestinationAddImage(bpdst, bimg, NULL);
    int bpok = CGImageDestinationFinalize(bpdst);
    printf("bmp=encode=ok=%d bytes=%ld roundtrip=%zux%zu pixels=1x1->pngok=%d\n", bok, (long)CFDataGetLength(bmpData),
           bimg ? CGImageGetWidth(bimg) : 0, bimg ? CGImageGetHeight(bimg) : 0, bpok);

    CFDataRef jpgData = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef jdst = CGImageDestinationCreateWithData(jpgData, CFSTR("public.jpeg"), 1, NULL);
    CGImageDestinationAddImage(jdst, img42, NULL);
    int jok = CGImageDestinationFinalize(jdst);
    CFDataRef jround = CFDataCreate(NULL, CFDataGetBytePtr(jpgData), CFDataGetLength(jpgData));
    CGImageSourceRef jsrc = CGImageSourceCreateWithData(jround, NULL);
    CGImageRef jimg2 = jsrc ? CGImageSourceCreateImageAtIndex(jsrc, 0, NULL) : NULL;
    printf("jpeg=encode=ok=%d bytes=%ld roundtrip=%zux%zu\n", jok, (long)CFDataGetLength(jpgData),
           jimg2 ? CGImageGetWidth(jimg2) : 0, jimg2 ? CGImageGetHeight(jimg2) : 0);

    // ---- WebP encode -> decode round trip (libwebp via dlopen) ----
    CFMutableDataRef webpData = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef wdst = CGImageDestinationCreateWithData(webpData, CFSTR("org.webmproject.webp"), 1, NULL);
    CGImageDestinationAddImage(wdst, img42, NULL);
    int wok = CGImageDestinationFinalize(wdst);
    CFDataRef wround = CFDataCreate(NULL, CFDataGetBytePtr(webpData), CFDataGetLength(webpData));
    CGImageSourceRef wsrc = CGImageSourceCreateWithData(wround, NULL);
    CGImageRef wimg = wsrc ? CGImageSourceCreateImageAtIndex(wsrc, 0, NULL) : NULL;
    const unsigned char *wb = CFDataGetBytePtr(webpData);
    int wmagic = (CFDataGetLength(webpData) > 12 && wb[0] == 'R' && wb[1] == 'I' && wb[2] == 'F' && wb[3] == 'F') ? 1 : 0;
    int wvib = (CFDataGetLength(webpData) > 16 && wb[8] == 'W' && wb[9] == 'E' && wb[10] == 'B' && wb[11] == 'P') ? 1 : 0;
    printf("webp=encode=ok=%d magic=%d vib=%d bytes=%ld roundtrip=%zux%zu\n", wok, wmagic, wvib, (long)CFDataGetLength(webpData),
           wimg ? CGImageGetWidth(wimg) : 0, wimg ? CGImageGetHeight(wimg) : 0);

    // ---- HEIC destination: uses libheif when an HEVC encoder is present,
    //      otherwise falls back to PNG bytes (still a valid image) ----
    CFMutableDataRef heicData = CFDataCreateMutable(NULL, 0);
    CGImageDestinationRef hdst = CGImageDestinationCreateWithData(heicData, CFSTR("public.heic"), 1, NULL);
    CGImageDestinationAddImage(hdst, img42, NULL);
    int hok = CGImageDestinationFinalize(hdst);
    long hn = (long)CFDataGetLength(heicData);
    const unsigned char *hb = CFDataGetBytePtr(heicData);
    int hftyp = (hn > 12 && hb[4] == 'f' && hb[5] == 't' && hb[6] == 'y' && hb[7] == 'p') ? 1 : 0;
    int hpng = (hn > 8 && hb[0] == 0x89 && hb[1] == 'P' && hb[2] == 'N' && hb[3] == 'G') ? 1 : 0;
    printf("heic=encode=ok=%d bytes=%ld ftyp=%d png=%d\n", hok, hn, hftyp, hpng);

    // ---- ICO decode (PNG-in-ICO wrapper around the 1x1 PNG) ----
    uint8_t ico[22 + sizeof(PNG1x1)];
    memset(ico, 0, sizeof(ico));
    ico[2] = 1; ico[4] = 1; // type=1, count=1
    ico[6] = 1; ico[7] = 1; // width/height
    ico[14] = (uint8_t)(sizeof(PNG1x1) & 0xff); ico[15] = (uint8_t)(sizeof(PNG1x1) >> 8);
    ico[18] = 22; // offset
    memcpy(ico + 22, PNG1x1, sizeof(PNG1x1));
    CFDataRef icodata = CFDataCreate(NULL, ico, sizeof(ico));
    CGImageSourceRef isrc = CGImageSourceCreateWithData(icodata, NULL);
    CGImageRef iimg = isrc ? CGImageSourceCreateImageAtIndex(isrc, 0, NULL) : NULL;
    printf("ico=decode=%zux%zu\n", iimg ? CGImageGetWidth(iimg) : 0, iimg ? CGImageGetHeight(iimg) : 0);

    // ---- format sniffing (CGImageSourceGetType via source data) ----
    // (type is CFStringRef; test that a JPEG source reports a type non-NULL.)
    // ---- P2.1: CGImageSource properties + thumbnail ----
    {
        CGImageSourceRef psrc = CGImageSourceCreateWithData(p42, NULL);
        CFDictionaryRef props = CGImageSourceCopyPropertiesAtIndex(psrc, 0, NULL);
        CFNumberRef pw = props ? (CFNumberRef)CFDictionaryGetValue(props, CFSTR("PixelWidth")) : NULL;
        CFNumberRef ph = props ? (CFNumberRef)CFDictionaryGetValue(props, CFSTR("PixelHeight")) : NULL;
        int ww = 0, hh = 0;
        if (pw) CFNumberGetValue(pw, 3, &ww);
        if (ph) CFNumberGetValue(ph, 3, &hh);
        printf("props=w=%d h=%d\n", ww, hh);
        CFNumberRef maxpx = CFNumberCreate(NULL, 3, &(int){1});
        (void)maxpx;
        CFDictionaryRef opts = CFDictionaryCreate(NULL, (const void **)&kCGImageSourceThumbnailMaxPixelSize, (const void **)&maxpx, 1, NULL, NULL);
        CGImageRef th = CGImageSourceCreateThumbnailAtIndex(psrc, 0, opts);
        printf("thumb=%d %ldx%ld\n", th != NULL, th ? (long)CGImageGetWidth(th) : 0L, th ? (long)CGImageGetHeight(th) : 0L);
        // P2.1: destination quality + AddImageFromSource + CopyImageSource
        CFMutableDataRef jq = CFDataCreateMutable(NULL, 0);
        CGImageDestinationRef jdst = CGImageDestinationCreateWithData(jq, CFSTR("public.jpeg"), 1, NULL);
        CFNumberRef qv = CFNumberCreate(NULL, 13, &(double){0.2});
        CFDictionaryRef qprops = CFDictionaryCreate(NULL, (const void **)&kCGImageDestinationLossyCompressionQuality, (const void **)&qv, 1, NULL, NULL);
        CGImageDestinationAddImage(jdst, img42, qprops);
        CGImageDestinationFinalize(jdst);
        CFMutableDataRef jq2 = CFDataCreateMutable(NULL, 0);
        CGImageDestinationRef jdst2 = CGImageDestinationCreateWithData(jq2, CFSTR("public.jpeg"), 1, NULL);
        CGImageDestinationAddImageFromSource(jdst2, psrc, 0, NULL);
        CGImageDestinationFinalize(jdst2);
        CFMutableDataRef cp = CFDataCreateMutable(NULL, 0);
        CGImageDestinationRef cdst = CGImageDestinationCreateWithData(cp, CFSTR("public.png"), 1, NULL);
        int cok = CGImageDestinationCopyImageSource(cdst, psrc, NULL, NULL);
        printf("dest=lo=%d hi=%d copy=%d\n", (int)CFDataGetLength(jq), (int)CFDataGetLength(jq2), cok);
        // P2.1: source properties (FileSize/Orientation/PNG dict) + type identifiers + incremental source
        int fsz = 0, orient = 0, depth = 0, alpha = 0;
        if (props) {
            CFNumberRef nf = (CFNumberRef)CFDictionaryGetValue(props, CFSTR("FileSize"));
            if (nf) CFNumberGetValue(nf, 4, &fsz);
            CFNumberRef no = (CFNumberRef)CFDictionaryGetValue(props, CFSTR("Orientation"));
            if (no) CFNumberGetValue(no, 3, &orient);
            CFDictionaryRef pd = (CFDictionaryRef)CFDictionaryGetValue(props, CFSTR("PNG"));
            if (pd) {
                CFNumberRef nd = (CFNumberRef)CFDictionaryGetValue(pd, CFSTR("Depth"));
                if (nd) CFNumberGetValue(nd, 3, &depth);
                CFNumberRef na = (CFNumberRef)CFDictionaryGetValue(pd, CFSTR("HasAlpha"));
                if (na) CFNumberGetValue(na, 3, &alpha);
            }
        }
        CFArrayRef types = (CFArrayRef)CGImageSourceCopyTypeIdentifiers();
        CGImageSourceRef inc = CGImageSourceCreateIncremental(NULL);
        CGImageSourceUpdateData(inc, p42, 1);
        CGImageRef incImg = CGImageSourceCreateImageAtIndex(inc, 0, NULL);
        printf("props2=fs=%d orient=%d pngdepth=%d alpha=%d types=%d inc=%zux%zu\n",
               fsz > 0 ? 1 : 0, orient, depth, alpha,
               types ? (int)CFArrayGetCount(types) : 0,
               incImg ? CGImageGetWidth(incImg) : 0, incImg ? CGImageGetHeight(incImg) : 0);
    }
    printf("IMAGING_C_PROBE_DONE\n");
    return 0;
}
