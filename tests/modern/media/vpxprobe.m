// P3.6 AVFoundation video codecs: VP8/VP9 encode via AVAssetWriter's pixel
// buffer adaptor (IVF container) + decode via AVAssetReaderTrackOutput.
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreVideo/CoreVideo.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) {
    @autoreleasepool {
        const char *dir = getenv("TMPDIR"); if (!dir || !*dir) dir = "/tmp";
        int w = 64, h = 48;
        for (int ci = 0; ci < 2; ci++) {
            const char *codec = ci == 0 ? "vp8" : "vp9";
            const char *fourcc = ci == 0 ? "vp08" : "vp09";
            char path[512];
            snprintf(path, sizeof path, "%s/dw_vpx_probe_%s.ivf", dir, codec);
            NSURL *u = [NSURL fileURLWithPath:[NSString stringWithUTF8String:path]];
            NSError *err = nil;
            AVAssetWriter *wr = [[AVAssetWriter alloc] initWithURL:u fileType:@"public.ivf" error:&err];
            NSDictionary *settings = @{ @"AVVideoCodecKey": [NSString stringWithUTF8String:fourcc],
                                        @"AVVideoWidthKey": @(w), @"AVVideoHeightKey": @(h) };
            AVAssetWriterInput *in = [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeVideo outputSettings:settings];
            AVAssetWriterInputPixelBufferAdaptor *ad = [AVAssetWriterInputPixelBufferAdaptor assetWriterInputPixelBufferAdaptorWithAssetWriterInput:in sourcePixelBufferAttributes:nil];
            [wr addInput:in];
            BOOL sw = [wr startWriting];
            [wr startSessionAtSourceTime:kCMTimeZero];
            int appended = 0;
            for (int f = 0; f < 3; f++) {
                CVPixelBufferRef pb = NULL;
                CVPixelBufferCreate(NULL, (size_t)w, (size_t)h, 0x52474241 /* 'RGBA' */, NULL, (void **)&pb);
                CVPixelBufferLockBaseAddress(pb, 0);
                unsigned char *p = (unsigned char *)CVPixelBufferGetBaseAddress(pb);
                for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) {
                    unsigned char *q = p + ((size_t)y * w + x) * 4;
                    q[0] = (unsigned char)(x * 4); q[1] = (unsigned char)(y * 5); q[2] = (unsigned char)(f * 80); q[3] = 255;
                }
                CVPixelBufferUnlockBaseAddress(pb, 0);
                if ([ad appendPixelBuffer:pb withPresentationTime:CMTimeMake(f, 30)]) appended++;
                CVPixelBufferRelease(pb);
            }
            [in markAsFinished];
            BOOL fin = [wr finishWriting];
            NSData *d = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]];
            const unsigned char *db = (const unsigned char *)[d bytes];
            int isIvf = d && d.length > 32 && memcmp(db, "DKIF", 4) == 0;
            int fourccOk = d && d.length > 32 && memcmp(db + 8, ci == 0 ? "VP80" : "VP90", 4) == 0;
            // decode via AVAssetReaderTrackOutput
            AVURLAsset *asset = [[AVURLAsset alloc] initWithURL:u options:nil];
            AVAssetReader *rd = [[AVAssetReader alloc] initWithAsset:asset error:&err];
            id track = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("AVAssetTrack"), sel_registerName("alloc"));
            track = ((id (*)(id, SEL))objc_msgSend)(track, sel_registerName("init"));
            AVAssetReaderTrackOutput *out = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:track outputSettings:nil];
            [rd addOutput:out];
            BOOL started = [rd startReading];
            int frames = 0, match = 0, lastB = -1;
            for (;;) {
                CMSampleBufferRef sb = [out copyNextSampleBuffer];
                if (!sb) break;
                CVPixelBufferRef vpb = CMSampleBufferGetImageBuffer(sb);
                if (vpb) {
                    CVPixelBufferLockBaseAddress(vpb, 0);
                    const unsigned char *q = (const unsigned char *)CVPixelBufferGetBaseAddress(vpb);
                    int b = q[((size_t)10 * w + 20) * 4 + 2];
                    int r = q[((size_t)10 * w + 20) * 4];
                    int g = q[((size_t)10 * w + 20) * 4 + 1];
                    if (r >= 70 && r <= 90 && g >= 45 && g <= 55) match++;
                    lastB = b;
                    CVPixelBufferUnlockBaseAddress(vpb, 0);
                    frames++;
                }
                CFRelease(sb);
            }
            printf("vpx=%s writer=%d appended=%d finished=%d ivf=%d fourcc=%d bytes=%d reader=%d frames=%d match=%d lastB=%d status=%ld\n",
                   codec, wr != nil ? 1 : 0, appended, fin ? 1 : 0, isIvf, fourccOk, (int)d.length,
                   started ? 1 : 0, frames, match, lastB, (long)[rd status]);
            remove(path);
        }
        printf("VPX_PROBE_DONE\n");
    }
    return 0;
}
