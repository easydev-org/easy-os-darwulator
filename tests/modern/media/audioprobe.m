// P3.6 AVFAudio gate: AVAudioPlayer state machine on a 2 s WAV — URL init +
// duration from RIFF header, prepareToPlay, play/pause/stop, currentTime,
// numberOfLoops, volume/rate, play-to-end delegate callback and automatic
// stop, plus re-play from the end.
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

@interface AVAudioPlayer (MProbe)
- (void)_dwAdvanceBy:(double)seconds;
@end
@interface NSString (APProbe)
- (const char *)UTF8String;
@end

static volatile int gDidFinish = 0;
static volatile int gFinishOK = 0;
@interface EndDel : NSObject <AVAudioPlayerDelegate>
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag;
@end
@implementation EndDel
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag { gDidFinish = 1; gFinishOK = flag ? 1 : 0; (void)player; }
@end

static void write_wav(const char *path, int seconds) {
    int dataLen = 8000 * seconds;
    unsigned char *buf = (unsigned char *)calloc(44 + (size_t)dataLen, 1);
    memcpy(buf, "RIFF", 4); unsigned int riff = 36 + (unsigned int)dataLen; memcpy(buf + 4, &riff, 4);
    memcpy(buf + 8, "WAVEfmt ", 8); unsigned int fl = 16; memcpy(buf + 16, &fl, 4);
    unsigned short pcm = 1, ch = 1; memcpy(buf + 20, &pcm, 2); memcpy(buf + 22, &ch, 2);
    unsigned int rate = 8000, br = 8000; memcpy(buf + 24, &rate, 4); memcpy(buf + 28, &br, 4);
    unsigned short al = 1, bits = 8; memcpy(buf + 32, &al, 2); memcpy(buf + 34, &bits, 2);
    memcpy(buf + 36, "data", 4); unsigned int dl = (unsigned int)dataLen; memcpy(buf + 40, &dl, 4);
    memset(buf + 44, 128, (size_t)dataLen);
    FILE *f = fopen(path, "wb"); if (f) { fwrite(buf, 1, 44 + (size_t)dataLen, f); fclose(f); }
    free(buf);
}

int main(void) {
    @autoreleasepool {
        const char *tmp = getenv("TMPDIR");
        if (!tmp || !*tmp) tmp = "/tmp";
        char path[1024];
        snprintf(path, sizeof path, "%s/dw_audio_probe.wav", tmp);
        write_wav(path, 2);
        NSError *err = nil;
        NSURL *url = [NSURL fileURLWithPath:[NSString stringWithUTF8String:path]];
        AVAudioPlayer *p = [[AVAudioPlayer alloc] initWithContentsOfURL:url error:&err];
        printf("audio=loaded=%d err=%d dur=%.1f channels=%lu\n", p != nil, err == nil ? 1 : 0, [p duration], (unsigned long)[p numberOfChannels]);
        printf("prep=%d playing=%d time=%.1f\n", [p prepareToPlay] ? 1 : 0, [p isPlaying] ? 1 : 0, [p currentTime]);

        [p setNumberOfLoops:0];
        [p setVolume:0.5f];
        [p play];
        printf("play=playing=%d\n", [p isPlaying] ? 1 : 0);
        [p _dwAdvanceBy:0.5];
        printf("adv=time=%.1f playing=%d\n", [p currentTime], [p isPlaying] ? 1 : 0);
        [p pause];
        printf("pause=playing=%d time=%.1f\n", [p isPlaying] ? 1 : 0, [p currentTime]);
        [p play];
        [p _dwAdvanceBy:0.25];
        [p setCurrentTime:0.5];
        printf("seek=time=%.1f\n", [p currentTime]);

        // play to end -> delegate callback + stop
        EndDel *del = [[EndDel alloc] init];
        [p setDelegate:del];
        [p _dwAdvanceBy:2.0];
        printf("end=time=%.1f playing=%d finished=%d ok=%d\n", [p currentTime], [p isPlaying] ? 1 : 0, gDidFinish, gFinishOK);
        // replay from end restarts at 0
        [p play];
        [p _dwAdvanceBy:0.1];
        printf("replay=time=%.1f playing=%d\n", [p currentTime], [p isPlaying] ? 1 : 0);
        [p stop];
        printf("stop=time=%.1f playing=%d\n", [p currentTime], [p isPlaying] ? 1 : 0);

        // loop count: one extra loop consumes numberOfLoops then stops
        gDidFinish = 0;
        [p setNumberOfLoops:1];
        [p play];
        [p _dwAdvanceBy:2.0];
        printf("loop1=time=%.1f playing=%d loops=%ld\n", [p currentTime], [p isPlaying] ? 1 : 0, (long)[p numberOfLoops]);
        [p _dwAdvanceBy:2.0];
        printf("loop2=time=%.1f playing=%d finished=%d\n", [p currentTime], [p isPlaying] ? 1 : 0, gDidFinish);

        // data init
        NSData *d = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]];
        AVAudioPlayer *p2 = [[AVAudioPlayer alloc] initWithData:d error:&err];
        printf("data=loaded=%d dur=%.1f\n", p2 != nil, p2 ? [p2 duration] : 0.0);
        printf("AUDIO_PROBE_DONE\n");
    }
    return 0;
}
