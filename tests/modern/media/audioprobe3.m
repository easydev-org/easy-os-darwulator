// P3.6 AVFAudio codecs: AVAudioFile WAV write/read round trip, MP3 encode
// (libmp3lame) + decode (libmpg123), AVAudioConverter sample-rate conversion.
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
#include <math.h>
int main(void) {
    @autoreleasepool {
        const char *dir = getenv("TMPDIR"); if (!dir || !*dir) dir = "/tmp";
        char wavPath[512], mp3Path[512];
        snprintf(wavPath, sizeof wavPath, "%s/dw_af_probe.wav", dir);
        snprintf(mp3Path, sizeof mp3Path, "%s/dw_af_probe.mp3", dir);
        AVAudioFormat *fmt = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:44100 channels:1];
        NSError *err = nil;
        AVAudioFile *wf = [[AVAudioFile alloc] initForWriting:[NSURL fileURLWithPath:[NSString stringWithUTF8String:wavPath]] settings:@{@"AVSampleRateKey": @44100, @"AVNumberOfChannelsKey": @1} error:&err];
        AVAudioPCMBuffer *buf = [[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:22050];
        float *ch = [buf floatChannelData][0];
        for (int i = 0; i < 22050; i++) ch[i] = 0.5f * sinf(2.0f * 3.14159265f * 440.0f * i / 44100.0f);
        [buf setFrameLength:22050];
        BOOL wok = [wf writeFromBuffer:buf error:&err];
        [wf close];
        AVAudioFile *rf = [[AVAudioFile alloc] initForReading:[NSURL fileURLWithPath:[NSString stringWithUTF8String:wavPath]] error:&err];
        printf("wav=write=%d read=%d len=%lld rate=%.0f ch=%lu\n", wok ? 1 : 0, rf != nil ? 1 : 0,
               (long long)[rf length], [[rf fileFormat] sampleRate], (unsigned long)[[rf fileFormat] channelCount]);
        AVAudioPCMBuffer *rb = [[AVAudioPCMBuffer alloc] initWithPCMFormat:[rf processingFormat] frameCapacity:22050];
        BOOL rok = [rf readIntoBuffer:rb error:&err];
        printf("wavread=ok=%d frames=%u\n", rok ? 1 : 0, (unsigned)[rb frameLength]);
        AVAudioFile *mf = [[AVAudioFile alloc] initForWriting:[NSURL fileURLWithPath:[NSString stringWithUTF8String:mp3Path]] settings:@{@"AVSampleRateKey": @44100, @"AVNumberOfChannelsKey": @1} error:&err];
        BOOL mok = [mf writeFromBuffer:buf error:&err];
        [mf close];
        NSData *md = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:mp3Path]];
        const unsigned char *mp = (const unsigned char *)[md bytes];
        int id3 = md && md.length > 3 && (mp[0] == 'I' && mp[1] == 'D' && mp[2] == '3' || (mp[0] == 0xFF && (mp[1] & 0xE0) == 0xE0)) ? 1 : 0;
        printf("mp3=write=%d bytes=%d magic=%d\n", mok ? 1 : 0, (int)md.length, id3);
        AVAudioFile *mrd = [[AVAudioFile alloc] initForReading:[NSURL fileURLWithPath:[NSString stringWithUTF8String:mp3Path]] error:&err];
        printf("mp3read=ok=%d len=%lld\n", mrd != nil ? 1 : 0, mrd ? (long long)[mrd length] : -1);
        AVAudioFormat *half = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:22050 channels:1];
        AVAudioConverter *conv = [[AVAudioConverter alloc] initFromFormat:fmt toFormat:half];
        AVAudioPCMBuffer *ob = [[AVAudioPCMBuffer alloc] initWithPCMFormat:half frameCapacity:22050];
        BOOL cok = [conv convertToBuffer:ob fromBuffer:buf error:&err];
        printf("conv=ok=%d frames=%u\n", cok ? 1 : 0, (unsigned)[ob frameLength]);
        remove(wavPath); remove(mp3Path);
        printf("AUDIO_CODEC_PROBE_DONE\n");
    }
    return 0;
}
