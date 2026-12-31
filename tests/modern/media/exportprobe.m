// P3.6 AVAssetExportSession gate: presets list, supported file types,
// compatibility check, timeRange/maxDuration defaults, real async export
// (copies the 2 s WAV source to outputURL), progress 1.0 + Completed,
// cancelExport -> Cancelled, missing source -> Failed.
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

@interface NSString (ExProbe)
- (const char *)UTF8String;
@end
@interface NSArray (ExProbe)
- (int)count;
@end

static void write_file(const char *path, const char *text) {
    FILE *f = fopen(path, "wb"); if (f) { fwrite(text, 1, strlen(text), f); fclose(f); }
}
static long file_size(const char *path) {
    FILE *f = fopen(path, "rb"); if (!f) return -1; fseek(f, 0, SEEK_END); long n = ftell(f); fclose(f); return n;
}

int main(void) {
    @autoreleasepool {
        const char *tmp = getenv("TMPDIR");
        if (!tmp || !*tmp) tmp = "/tmp";
        char inPath[1024], outPath[1024];
        snprintf(inPath, sizeof inPath, "%s/dw_export_in.wav", tmp);
        snprintf(outPath, sizeof outPath, "%s/dw_export_out.wav", tmp);
        remove(outPath);
        // a small WAV-ish payload (the exporter copies the bytes through)
        {
            FILE *f = fopen(inPath, "wb");
            if (f) { unsigned char buf[2048]; for (int i = 0; i < 2048; i++) buf[i] = (unsigned char)(i & 0xff); fwrite(buf, 1, sizeof buf, f); fclose(f); }
        }
        NSURL *inURL = [NSURL fileURLWithPath:[NSString stringWithUTF8String:inPath]];
        NSURL *outURL = [NSURL fileURLWithPath:[NSString stringWithUTF8String:outPath]];
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:inURL options:nil];

        printf("presets=%d passthrough=%d\n", (int)[[AVAssetExportSession allExportPresets] count],
               [AVAssetExportPresetPassthrough isEqualToString:@"AVAssetExportPresetPassthrough"] ? 1 : 0);

        AVAssetExportSession *s = [[AVAssetExportSession alloc] initWithAsset:asset presetName:AVAssetExportPresetPassthrough];
        printf("session=created=%d preset=%d status=%ld\n", s != nil,
               [[s presetName] isEqualToString:@"AVAssetExportPresetPassthrough"] ? 1 : 0, (long)[s status]);
        NSArray *types = [s supportedFileTypes];
        int hasMpeg4 = 0, hasQTMovie = 0;
        for (int i = 0; i < (int)[types count]; i++) {
            NSString *t = (NSString *)[types objectAtIndexedSubscript:i];
            if ([t isEqualToString:AVFileTypeMPEG4]) hasMpeg4 = 1;
            if ([t isEqualToString:AVFileTypeQuickTimeMovie]) hasQTMovie = 1;
        }
        printf("types=%d hasMpeg4=%d hasQTMovie=%d\n", (int)[types count], hasMpeg4, hasQTMovie);
        s.outputURL = outURL;
        s.outputFileType = AVFileTypeQuickTimeMovie;
        __block int compat = -1;
        [AVAssetExportSession determineCompatibilityOfExportPreset:AVAssetExportPresetPassthrough withAsset:asset outputFileType:AVFileTypeQuickTimeMovie completionHandler:^(BOOL c) { compat = c ? 1 : 0; }];
        printf("compat=%d timeRange=%.1f\n", compat, (double)[s timeRange].duration.value / (double)([s timeRange].duration.timescale ? [s timeRange].duration.timescale : 1));

        __block int finished = 0;
        [s exportAsynchronouslyWithCompletionHandler:^{ finished = 1; }];
        printf("export=finished=%d status=%ld progress=%.1f size=%ld\n", finished, (long)[s status], [s progress], file_size(outPath));

        // cancel before export
        AVAssetExportSession *c = [[AVAssetExportSession alloc] initWithAsset:asset presetName:AVAssetExportPresetPassthrough];
        [c cancelExport];
        printf("cancel=status=%ld\n", (long)[c status]);

        // missing source -> Failed
        AVURLAsset *bad = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:@"/nonexistent/no.wav"] options:nil];
        AVAssetExportSession *f = [[AVAssetExportSession alloc] initWithAsset:bad presetName:AVAssetExportPresetPassthrough];
        f.outputURL = [NSURL fileURLWithPath:[NSString stringWithUTF8String:"/tmp/dw_export_never.wav"]];
        __block int fdone = 0;
        [f exportAsynchronouslyWithCompletionHandler:^{ fdone = 1; }];
        printf("fail=done=%d status=%ld\n", fdone, (long)[f status]);
        remove(inPath); remove(outPath);
        printf("EXPORT_PROBE_DONE\n");
    }
    return 0;
}
