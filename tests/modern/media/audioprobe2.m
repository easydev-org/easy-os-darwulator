// P3.6 AVFAudio: AVAudioFormat / AVAudioPCMBuffer / AVAudioTime /
// AVAudioEngine manual rendering (player node buffer → output buffer).
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#include <stdio.h>
int main(void) {
    @autoreleasepool {
        AVAudioFormat *fmt = [[AVAudioFormat alloc] initStandardFormatWithSampleRate:48000 channels:1];
        printf("fmt=rate=%.0f ch=%lu common=%lu std=%d inter=%d\n", [fmt sampleRate], (unsigned long)[fmt channelCount],
               (unsigned long)[fmt commonFormat], [fmt isStandard] ? 1 : 0, [fmt isInterleaved] ? 1 : 0);
        AVAudioPCMBuffer *buf = [[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:8];
        float *ch = [buf floatChannelData][0];
        for (int i = 0; i < 4; i++) ch[i] = (float)(i + 1);
        [buf setFrameLength:4];
        printf("buf=cap=%u len=%u stride=%lu fc=%d\n", (unsigned)[buf frameCapacity], (unsigned)[buf frameLength],
               (unsigned long)[buf stride], [buf floatChannelData] != NULL);
        AVAudioEngine *eng = [[AVAudioEngine alloc] init];
        AVAudioPlayerNode *pl = [[AVAudioPlayerNode alloc] init];
        [eng attachNode:pl];
        [eng connect:pl to:[eng mainMixerNode] format:fmt];
        NSError *err = nil;
        BOOL ok = [eng enableManualRenderingMode:AVAudioEngineManualRenderingModeOffline format:fmt maximumFrameCount:4 error:&err];
        [eng startAndReturnError:&err];
        [pl scheduleBuffer:buf completionHandler:nil];
        [pl play];
        AVAudioPCMBuffer *out = [[AVAudioPCMBuffer alloc] initWithPCMFormat:fmt frameCapacity:4];
        AVAudioEngineManualRenderingStatus st = [eng renderOffline:4 toBuffer:out error:&err];
        float *o = [out floatChannelData][0];
        printf("eng=ok=%d manual=%d st=%ld len=%u out=%.0f,%.0f,%.0f,%.0f stime=%lld\n", ok, [eng isInManualRenderingMode] ? 1 : 0,
               (long)st, (unsigned)[out frameLength], o[0], o[1], o[2], o[3], (long long)[eng manualRenderingSampleTime]);
        AVAudioTime *t = [AVAudioTime timeWithSampleTime:100 atRate:48000];
        printf("time=valid=%d st=%lld rate=%.0f host=%d\n", [t isSampleTimeValid] ? 1 : 0, (long long)[t sampleTime],
               [t sampleRate], [t isHostTimeValid] ? 1 : 0);
    }
    return 0;
}
