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
    }
    return 0;
}
