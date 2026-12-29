#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <Security/Security.h>
#import <ImageIO/ImageIO.h>
#import <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <string.h>

#include <string>
#include <vector>
#include <map>
#include <algorithm>

// C++ (libc++) side: small computation whose result feeds the ObjC/AppKit flow.
static std::string cxx_tag(void) {
    std::vector<std::string> v{"appkit", "cxx", "mixed"};
    std::sort(v.begin(), v.end());
    std::map<std::string, int> m;
    for (size_t i = 0; i < v.size(); i++) m[v[i]] = (int)i;
    std::string out;
    for (size_t i = 0; i < v.size(); i++) {
        if (i) out += "+";
        out += v[i];
    }
    out += ":" + std::to_string(m["mixed"]);
    return out;
}

static CFStringRef S(const char *s) { return CFStringCreateWithCString(NULL, s, kCFStringEncodingUTF8); }

int main(void) {
    @autoreleasepool {
        // 1) AppKit app bootstrap (headless).
        NSApplication *app = [NSApplication sharedApplication];
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];
        [app finishLaunching];
        printf("app=%d policy=%d\n", app != nil, (int)[app activationPolicy]);

        // 2) C++ runtime interop.
        std::string tag = cxx_tag();
        printf("cxx=%s\n", tag.c_str());

        // 3) Networking: fetch a PNG over HTTP from the local test server.
        NSString *urlStr = [NSString stringWithUTF8String:(getenv("DW_TEST_URL") ?: "http://127.0.0.1:18080/pixel.png")];
        NSURL *url = [NSURL URLWithString:urlStr];
        __block NSData *fetched = nil;
        __block NSInteger status = 0;
        __block int done = 0;
        NSURLSessionDataTask *task = [[NSURLSession sharedSession]
            dataTaskWithURL:url
            completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
                fetched = data;
                if (resp && [resp respondsToSelector:@selector(statusCode)]) {
                    status = [(NSHTTPURLResponse *)resp statusCode];
                }
                done = 1;
            }];
        [task resume];
        for (int i = 0; i < 10000 && !done; i++) usleep(1000);
        printf("http done=%d status=%ld bytes=%ld\n", done, (long)status, (long)(fetched ? fetched.length : 0));
        if (!fetched || fetched.length == 0) { printf("HTTP_FAIL\n"); return 1; }

        // 4) ImageIO decode of the fetched PNG.
        CFDataRef fetchedCF = CFDataCreate(NULL, (const UInt8 *)fetched.bytes, (CFIndex)fetched.length);
        CGImageSourceRef src = CGImageSourceCreateWithData(fetchedCF, NULL);
        CGImageRef cg = src ? CGImageSourceCreateImageAtIndex(src, 0, NULL) : NULL;
        printf("decode=%d %ldx%ld\n", cg != NULL, (long)(cg ? CGImageGetWidth(cg) : 0), (long)(cg ? CGImageGetHeight(cg) : 0));
        if (!cg) { printf("DECODE_FAIL\n"); return 1; }

        // 5) AppKit NSImage + NSBitmapImageRep round trip.
        NSImage *image = [[NSImage alloc] initWithSize:NSMakeSize((double)CGImageGetWidth(cg), (double)CGImageGetHeight(cg))];
        printf("nsimage=%d size=%.0fx%.0f\n", image != nil, image.size.width, image.size.height);

        CFMutableDataRef outData = CFDataCreateMutable(NULL, 0);
        CGImageDestinationRef dst = CGImageDestinationCreateWithData(outData, CFSTR("public.png"), 1, NULL);
        CGImageDestinationAddImage(dst, cg, NULL);
        int enc = CGImageDestinationFinalize(dst);
        printf("encode=%d bytes=%ld\n", enc, (long)CFDataGetLength(outData));

        NSBitmapImageRep *rep = [[NSBitmapImageRep alloc]
            initWithBitmapDataPlanes:NULL pixelsWide:1 pixelsHigh:1
            bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO
            colorSpaceName:NSDeviceRGBColorSpace bytesPerRow:4 bitsPerPixel:32];
        NSData *repPng = [rep representationUsingType:NSBitmapImageFileTypePNG properties:@{}];
        printf("bitmaprep=%d %ldx%ld png=%ld\n", rep != nil, (long)rep.pixelsWide, (long)rep.pixelsHigh, (long)(repPng ? repPng.length : 0));

        // 6) Keychain: store the fetched PNG bytes under a service/account, read back.
        CFMutableDictionaryRef q = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(q, kSecClass, kSecClassGenericPassword);
        CFDictionarySetValue(q, kSecAttrService, S("com.example.dw.mixed"));
        CFDictionarySetValue(q, kSecAttrAccount, S("fetched"));
        SecItemDelete(q);
        CFMutableDictionaryRef add = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(add, kSecClass, kSecClassGenericPassword);
        CFDictionarySetValue(add, kSecAttrService, S("com.example.dw.mixed"));
        CFDictionarySetValue(add, kSecAttrAccount, S("fetched"));
        CFDictionarySetValue(add, kSecValueData, fetchedCF);
        OSStatus stAdd = SecItemAdd(add, NULL);
        CFMutableDictionaryRef get = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(get, kSecClass, kSecClassGenericPassword);
        CFDictionarySetValue(get, kSecAttrService, S("com.example.dw.mixed"));
        CFDictionarySetValue(get, kSecAttrAccount, S("fetched"));
        CFDictionarySetValue(get, kSecReturnData, kCFBooleanTrue);
        CFTypeRef res = NULL;
        OSStatus stGet = SecItemCopyMatching(get, &res);
        int same = (stGet == 0 && res && CFDataGetLength((CFDataRef)res) == CFDataGetLength(fetchedCF));
        printf("keychain add=%d get=%d match=%d len=%ld\n", (int)stAdd, (int)stGet, same, (long)(res ? CFDataGetLength((CFDataRef)res) : 0));
        OSStatus stDel = SecItemDelete(q);
        printf("keychain del=%d\n", (int)stDel);

        // 7) C++ + ObjC combined: bridge the C++ result into an NSString.
        NSString *title = [NSString stringWithUTF8String:tag.c_str()];
        printf("title=%s len=%ld\n", [title UTF8String], (long)title.length);
        printf("MIXED_DONE\n");
    }
    return 0;
}
