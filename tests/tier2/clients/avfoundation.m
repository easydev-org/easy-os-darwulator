#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#include <stdio.h>
int main(void) {
    @autoreleasepool {
        NSURL *url = [NSURL fileURLWithPath:@"/tmp/demo.mov"];
        AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url options:nil];
        AVPlayerItem *item = [AVPlayerItem playerItemWithAsset:asset];
        AVPlayer *player = [AVPlayer playerWithPlayerItem:item];
        printf("asset=%d item=%d player=%d playable=%d\n", asset != nil, item != nil, player != nil, asset.playable ? 1 : 0);
        [player play];
        printf("rate=%.0f tcs=%d\n", player.rate, (int)player.timeControlStatus);
        [player pause];
        printf("rate2=%.0f tcs2=%d\n", player.rate, (int)player.timeControlStatus);

        // Real media duration from WAV headers (set by run.sh via DW_AV_WAV1/2).
        const char *w1 = getenv("DW_AV_WAV1"), *w2 = getenv("DW_AV_WAV2");
        if (w1 && w2) {
            AVURLAsset *a1 = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:w1]] options:nil];
            AVURLAsset *a2 = [AVURLAsset URLAssetWithURL:[NSURL fileURLWithPath:[NSString stringWithUTF8String:w2]] options:nil];
            printf("duration=%.2f=%.2f\n", (double)a1.duration.value / (double)(a1.duration.timescale ? a1.duration.timescale : 1), (double)a2.duration.value / (double)(a2.duration.timescale ? a2.duration.timescale : 1));
        }
    }
    return 0;
}
