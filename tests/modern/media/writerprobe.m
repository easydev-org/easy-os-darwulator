// P3.6 AVFoundation: AVAssetWriter + AVAssetWriterInput over a WAV — status
// Unknown → Writing → Completed, appendSampleBuffer (CMBlockBuffer payload),
// finishWritingWithCompletionHandler writes a RIFF/WAVE file; cancel path.
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
int main(void) {
    @autoreleasepool {
        const char *path = getenv("DW_OUT");
        NSURL *u = [NSURL fileURLWithPath:[NSString stringWithUTF8String:path]];
        NSError *err = nil;
        AVAssetWriter *w = [[AVAssetWriter alloc] initWithURL:u fileType:AVFileTypeWAVE error:&err];
        AVAssetWriterInput *in = [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeAudio outputSettings:nil];
        printf("writer=ok=%d canAdd=%d\n", w != nil, [w canAddInput:in] ? 1 : 0);
        [w addInput:in];
        BOOL sw = [w startWriting];
        [w startSessionAtSourceTime:kCMTimeZero];
        void *bb = malloc(24); void *data = calloc(1, 1000);
        ((void **)bb)[0] = data; ((size_t *)bb)[1] = 1000;
        void *sb = malloc(40); memset(sb, 0, 40); ((void **)sb)[0] = bb;
        BOOL ap = [in appendSampleBuffer:(CMSampleBufferRef)sb];
        printf("write=started=%d ready=%d append=%d status=%ld\n", sw ? 1 : 0, [in isReadyForMoreMediaData] ? 1 : 0, ap ? 1 : 0, (long)[w status]);
        [in markAsFinished];
        __block int done = 0;
        [w finishWritingWithCompletionHandler:^{ done = 1; }];
        NSData *out = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]];
        const unsigned char *p = (const unsigned char *)[out bytes];
        printf("finish=done=%d status=%ld len=%d riff=%d wave=%d\n", done, (long)[w status], (int)[out length],
               out && out.length >= 4 && memcmp(p, "RIFF", 4) == 0 ? 1 : 0,
               out && out.length >= 12 && memcmp(p + 8, "WAVE", 4) == 0 ? 1 : 0);
        // cancel path
        AVAssetWriter *w2 = [[AVAssetWriter alloc] initWithURL:u fileType:AVFileTypeMPEG4 error:&err];
        [w2 startWriting];
        [w2 cancelWriting];
        printf("cancel=status=%ld missing=%d\n", (long)[w2 status], [[AVAssetWriter alloc] initWithURL:nil fileType:AVFileTypeMPEG4 error:&err] == nil ? 1 : 0);
        printf("WRITER_PROBE_DONE\n");
    }
    return 0;
}
