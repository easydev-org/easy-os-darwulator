// P3.6 AVFoundation: AVAssetReader + AVAssetReaderTrackOutput over a WAV —
// status machine Unknown → Reading → Completed, copyNextSampleBuffer chunks
// (CMBlockBuffer data via CMSampleBufferGetDataBuffer/CMBlockBufferGetDataPointer),
// cancelReading → Cancelled, canAddOutput.
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdio.h>
#include <stdlib.h>
extern void CMSampleBufferRelease(void *sb);
int main(void) {
    @autoreleasepool {
        const char *path = getenv("DW_WAV");
        AVURLAsset *a = [[AVURLAsset alloc] initWithURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:path]] options:nil];
        NSError *err = nil;
        AVAssetReader *r = [[AVAssetReader alloc] initWithAsset:a error:&err];
        id t = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("AVAssetTrack"), sel_registerName("alloc"));
        t = ((id (*)(id, SEL))objc_msgSend)(t, sel_registerName("init"));
        AVAssetReaderTrackOutput *out = [AVAssetReaderTrackOutput assetReaderTrackOutputWithTrack:t outputSettings:nil];
        BOOL canAdd = [r canAddOutput:out];
        [r addOutput:out];
        BOOL started = [r startReading];
        size_t total = 0, firstLen = 0, firstPtr = 0;
        int chunks = 0;
        for (;;) {
            CMSampleBufferRef sb = [out copyNextSampleBuffer];
            if (!sb) break;
            void *bb = CMSampleBufferGetDataBuffer(sb);
            size_t len = CMBlockBufferGetDataLength(bb);
            char *p = NULL; size_t tot = 0;
            if (CMBlockBufferGetDataPointer(bb, 0, &firstLen, &tot, &p) == 0 && p && len > 0 && firstPtr == 0) firstPtr = (size_t)(unsigned char)p[0];
            total += len;
            chunks++;
            CMSampleBufferRelease(sb);
            if (chunks > 1000) break;
        }
        printf("reader=asset=%d status=%ld canAdd=%d started=%d chunks=%d total=%zu first=%zu status2=%ld\n",
               a != nil, (long)[r status], canAdd ? 1 : 0, started ? 1 : 0, chunks, total, firstLen, (long)[r status]);
        // cancel path
        AVAssetReader *r2 = [[AVAssetReader alloc] initWithAsset:a error:&err];
        [r2 addOutput:out];
        [r2 startReading];
        printf("cancel=before=%ld ", (long)[r2 status]);
        [r2 cancelReading];
        printf("after=%ld\n", (long)[r2 status]);
        printf("missing=reader=%d\n", [[AVAssetReader alloc] initWithAsset:nil error:&err] == nil ? 1 : 0);
        printf("READER_PROBE_DONE\n");
    }
    return 0;
}
