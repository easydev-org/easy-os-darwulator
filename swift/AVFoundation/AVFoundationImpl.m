#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

@interface AVURLAsset ()
@property (nonatomic, strong) NSURL *URL;
@property (nonatomic) double duration;
@property (nonatomic) BOOL playableFlag;
@end
@implementation AVAsset
- (BOOL)isPlayable { return YES; }
- (BOOL)hasProtectedContent { return NO; }
@end

@implementation AVURLAsset
- (instancetype)initWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options {
    self = [super init];
    if (self) { self.URL = URL ?: [NSURL fileURLWithPath:@"/"]; self.playableFlag = YES; }
    return self;
}
+ (instancetype)URLAssetWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options {
    return [[self alloc] initWithURL:URL options:options];
}
@end

@interface AVPlayerItem ()
@property (nonatomic, strong) AVURLAsset *asset;
@property (nonatomic) AVPlayerItemStatus status;
@property (nonatomic) double duration;
@end
@implementation AVPlayerItem
- (instancetype)init { self = [super init]; if (self) { _status = AVPlayerItemStatusReadyToPlay; } return self; }
- (instancetype)initWithAsset:(AVURLAsset *)asset { self = [self init]; if (self) _asset = asset; return self; }
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithAsset:[[AVURLAsset alloc] initWithURL:URL options:nil]]; }
+ (instancetype)playerItemWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)playerItemWithAsset:(AVURLAsset *)asset { return [[self alloc] initWithAsset:asset]; }
- (double)duration { return _asset ? _asset.duration : 0; }
@end

@interface AVPlayer ()
@property (nonatomic) float rate;
@property (nonatomic, strong) AVPlayerItem *currentItem;
@property (nonatomic) double currentTime;
@property (nonatomic) AVPlayerStatus status;
@property (nonatomic) float volume;
@property (nonatomic) BOOL muted;
@property (nonatomic) AVPlayerActionAtItemEnd actionAtItemEnd;
@end
@implementation AVPlayer
- (instancetype)init { self = [super init]; if (self) { _rate = 0; _volume = 1.0f; _status = AVPlayerStatusReadyToPlay; _actionAtItemEnd = AVPlayerActionAtItemEndPause; } return self; }
- (instancetype)initWithPlayerItem:(AVPlayerItem *)item { self = [self init]; if (self) _currentItem = item; return self; }
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithPlayerItem:[[AVPlayerItem alloc] initWithURL:URL]]; }
+ (instancetype)playerWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)playerWithPlayerItem:(AVPlayerItem *)item { return [[self alloc] initWithPlayerItem:item]; }
- (void)play { self.rate = 1.0f; }
- (void)pause { self.rate = 0.0f; }
- (void)seekToTime:(double)time { self.currentTime = time; }
- (AVPlayerTimeControlStatus)timeControlStatus { return self.rate > 0 ? AVPlayerTimeControlStatusPlaying : AVPlayerTimeControlStatusPaused; }
@end
