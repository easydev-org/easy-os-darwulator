// P3.6 media gate: AVFoundation playback timeline (rate/seek/currentTime,
// periodic + boundary observers, play-to-end pause + didPlayToEndTime
// notification, item status/error) and WebKit DOM access from JavaScript
// (body.textContent, getElementById, getElementsByTagName-style loops).
#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <WebKit/WebKit.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

@interface NSString (MProbe)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
- (NSUInteger)length;
@end
@interface NSNumber (MProbe)
- (double)doubleValue;
- (int)intValue;
@end
@interface NSArray (MProbe)
- (int)count;
- (id)objectAt:(int)i;
- (id)firstObject;
@end
@interface NSValue (MProbe)
+ (NSValue *)valueWithDouble:(double)v;
@end
@interface AVPlayer (MProbe)
- (void)_dwAdvanceBy:(double)seconds;
@end
@interface NSFileManager (MProbe)
+ (id)defaultManager;
@end
@interface NSData (MProbe)
+ (id)dataWithBytes:(const void *)b length:(NSUInteger)n;
- (BOOL)writeToFile:(NSString *)p atomically:(BOOL)a;
@end

// 1-second silent WAV, 8000 Hz mono 8-bit (byte rate 8000).
static NSData *make_wav(double seconds) {
    unsigned int dataLen = (unsigned int)(8000 * seconds);
    unsigned char *buf = (unsigned char *)calloc(44 + dataLen, 1);
    memcpy(buf, "RIFF", 4);
    unsigned int riffLen = 36 + dataLen; memcpy(buf + 4, &riffLen, 4);
    memcpy(buf + 8, "WAVEfmt ", 8);
    unsigned int fmtLen = 16; memcpy(buf + 16, &fmtLen, 4);
    unsigned short pcm = 1, ch = 1; memcpy(buf + 20, &pcm, 2); memcpy(buf + 22, &ch, 2);
    unsigned int rate = 8000; memcpy(buf + 24, &rate, 4);
    unsigned int byteRate = 8000; memcpy(buf + 28, &byteRate, 4);
    unsigned short align = 1, bits = 8; memcpy(buf + 32, &align, 2); memcpy(buf + 34, &bits, 2);
    memcpy(buf + 36, "data", 4); memcpy(buf + 40, &dataLen, 4);
    for (unsigned int i = 0; i < dataLen; i++) buf[44 + i] = 128;
    NSData *d = [NSData dataWithBytes:buf length:44 + dataLen];
    free(buf);
    return d;
}

static volatile int gEnded = 0;
@interface EndObserver : NSObject
- (void)itemEnded:(id)note;
@end
@implementation EndObserver
- (void)itemEnded:(id)note { gEnded = 1; (void)note; }
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        const char *tmp = getenv("TMPDIR");
        if (!tmp || !*tmp) tmp = "/tmp";
        char path[1024];
        snprintf(path, sizeof path, "%s/dw_media_probe.wav", tmp);
        {
            int dataLen = 16000;
            unsigned char buf[44 + 16000];
            memset(buf, 0, sizeof buf);
            memcpy(buf, "RIFF", 4); unsigned int riff = 36 + dataLen; memcpy(buf + 4, &riff, 4);
            memcpy(buf + 8, "WAVEfmt ", 8); unsigned int fl = 16; memcpy(buf + 16, &fl, 4);
            unsigned short pcm = 1, ch = 1; memcpy(buf + 20, &pcm, 2); memcpy(buf + 22, &ch, 2);
            unsigned int rate = 8000, br = 8000; memcpy(buf + 24, &rate, 4); memcpy(buf + 28, &br, 4);
            unsigned short al = 1, bits = 8; memcpy(buf + 32, &al, 2); memcpy(buf + 34, &bits, 2);
            memcpy(buf + 36, "data", 4); unsigned int dl = dataLen; memcpy(buf + 40, &dl, 4);
            memset(buf + 44, 128, dataLen);
            FILE *f = fopen(path, "wb"); if (f) { fwrite(buf, 1, sizeof buf, f); fclose(f); }
        }

        // ---- asset/item/player basics ----
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:path]] options:nil];
        AVPlayerItem *item = [AVPlayerItem playerItemWithAsset:asset];
        AVPlayer *player = [AVPlayer playerWithPlayerItem:item];
        printf("media=asset=%d item=%d player=%d playable=%d\n", asset != nil, item != nil, player != nil, asset.playable ? 1 : 0);
        double dur = (double)item.duration.value / (double)(item.duration.timescale ? item.duration.timescale : 1);
        printf("duration=%.2f status=%d\n", dur, (int)item.status);

        // ---- play / rate / timeControlStatus ----
        [player play];
        printf("play=rate=%.0f tcs=%d\n", player.rate, (int)player.timeControlStatus);
        __block int periodic = 0; __block double lastT = -1;
        [player addPeriodicTimeObserverForInterval:CMTimeMake(1, 4) queue:NULL usingBlock:^(CMTime t) {
            periodic++;
            lastT = (double)t.value / (double)(t.timescale ? t.timescale : 1);
        }];
        [player _dwAdvanceBy:0.5];
        printf("advance=periodic=%d t=%.1f\n", periodic, lastT);
        [player _dwAdvanceBy:1.0];
        printf("advance2=periodic=%d t=%.1f\n", periodic, (double)[player currentTime].value / (double)([player currentTime].timescale ? [player currentTime].timescale : 1));

        // ---- seek + completion ----
        __block int seekDone = 0;
        [player seekToTime:CMTimeMake(500, 1000) completionHandler:^(BOOL finished) { seekDone = finished ? 1 : 0; }];
        double ct = (double)[player currentTime].value / (double)([player currentTime].timescale ? [player currentTime].timescale : 1);
        printf("seek=time=%.1f done=%d\n", ct, seekDone);

        // ---- boundary observer + play to end ----
        int n = 1;
        NSMutableArray *marks = [NSMutableArray array];
        [marks addObject:[NSNumber numberWithDouble:1.0]];
        __block int boundary = 0;
        [player addBoundaryTimeObserverForTimes:marks queue:NULL usingBlock:^{ boundary++; }];
        // Notification observer (selector based) via NSNotificationCenter.
        EndObserver *eo = [[EndObserver alloc] init];
        [[NSNotificationCenter defaultCenter] addObserver:eo selector:@selector(itemEnded:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
        [player _dwAdvanceBy:1.8];    // crosses 1.0 boundary? prev=0.5, now=2.3 -> end
        printf("end=rate=%.0f tcs=%d ended=%d boundary=%d notify=%d\n",
               player.rate, (int)player.timeControlStatus, gEnded, boundary, gEnded ? 1 : 0);
        (void)n;
        [[NSNotificationCenter defaultCenter] removeObserver:eo];

        // ---- missing file -> item failed ----
        AVURLAsset *bad = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:@"/nonexistent/x.wav"] options:nil];
        AVPlayerItem *badItem = [AVPlayerItem playerItemWithAsset:bad];
        printf("missing=asset=%d status=%d\n", bad != nil, (int)badItem.status);

        // ---- WebKit: DOM access from JavaScript ----
        WKWebViewConfiguration *cfg = [[WKWebViewConfiguration alloc] init];
        cfg.websiteDataStore = [WKWebsiteDataStore nonPersistentDataStore];
        WKWebView *wv = [[WKWebView alloc] initWithFrame:NSMakeRect(0, 0, 320, 240) configuration:cfg];
        [wv loadHTMLString:@"<html><head><title>DOM Page</title></head><body><div id=\"msg\">Hello DOM</div><p name=\"n1\">Para text</p></body></html>" baseURL:nil];
        __block NSString *r1 = nil, *r2 = nil, *r3 = nil;
        [wv evaluateJavaScript:@"document.title + '|' + document.getElementById('msg').innerHTML" completionHandler:^(id r, NSError *e) { r1 = (NSString *)r; }];
        [wv evaluateJavaScript:@"document.body.textContent.indexOf('Hello DOM') >= 0 ? 'has-text' : 'no-text'" completionHandler:^(id r, NSError *e) { r2 = (NSString *)r; }];
        [wv evaluateJavaScript:@"(function(){var e=document.getElementById('n1'); return e ? 'byid=' + e.innerHTML : 'byid=missing';})()" completionHandler:^(id r, NSError *e) { r3 = (NSString *)r; }];
        printf("webkit=title=%s\n", wv.title ? [wv.title UTF8String] : "(null)");
        printf("dom=%s text=%s\n", r1 ? [r1 UTF8String] : "(null)", r2 ? [r2 UTF8String] : "(null)");
        printf("dom2=%s\n", r3 ? [r3 UTF8String] : "(null)");
        printf("MEDIA_PROBE_DONE\n");
    }
    return 0;
}
