#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

#import <CoreMedia/CoreMedia.h>

static CMTime dw_make_time(double secs) {
    CMTime t; t.value = (CMTimeValue)(secs * 1000.0); t.timescale = 1000; t.flags = kCMTimeFlags_Valid; t.epoch = 0; return t;
}
static double dw_time_secs(CMTime t) {
    if (t.timescale == 0) return 0.0;
    return (double)t.value / (double)t.timescale;
}

@interface AVURLAsset ()
@property (nonatomic, strong) NSURL *URL;
@property (nonatomic) CMTime duration;
@property (nonatomic) BOOL playableFlag;
@property (nonatomic) BOOL readableFlag;
@end
@interface NSURL (DWAV)
- (const char *)pathCString;
@end

@implementation AVAsset
- (BOOL)isPlayable { return YES; }
- (BOOL)hasProtectedContent { return NO; }
@end

// Parse media duration (seconds) from WAV (RIFF) or MP4/MOV (moov/mvhd) files.
static double dw_media_duration(NSData *d) {
    if (!d || d.length < 12) return 0.0;
    const unsigned char *p = (const unsigned char *)[d bytes];
    NSUInteger n = d.length;
    // RIFF/WAVE: bytes 0..3 "RIFF", 8..11 "WAVE"; find "fmt " (byte rate at +16) and "data" (size at +4).
    if (p[0] == 'R' && p[1] == 'I' && p[2] == 'F' && p[3] == 'F' && p[8] == 'W' && p[9] == 'A' && p[10] == 'V' && p[11] == 'E') {
        NSUInteger pos = 12;
        unsigned long byte_rate = 0, data_size = 0;
        while (pos + 8 <= n) {
            unsigned long sz = p[pos+4] | (p[pos+5] << 8) | (p[pos+6] << 16) | ((unsigned long)p[pos+7] << 24);
            if (p[pos] == 'f' && p[pos+1] == 'm' && p[pos+2] == 't' && p[pos+3] == ' ' && pos + 12 + 12 <= n) {
                byte_rate = p[pos+8+8] | (p[pos+8+9] << 8) | (p[pos+8+10] << 16) | ((unsigned long)p[pos+8+11] << 24);
            } else if (p[pos] == 'd' && p[pos+1] == 'a' && p[pos+2] == 't' && p[pos+3] == 'a') {
                data_size = sz;
            }
            pos += 8 + sz + (sz & 1);
        }
        if (byte_rate > 0 && data_size > 0) return (double)data_size / (double)byte_rate;
        return 0.0;
    }
    // ISO BMFF (MP4/MOV): walk boxes to "moov" then "mvhd": version 0: timescale at +12, duration at +16; version 1: timescale at +20, duration at +24.
    NSUInteger pos = 0;
    unsigned long long timescale = 0, duration = 0;
    while (pos + 8 <= n) {
        unsigned long long sz = ((unsigned long long)p[pos] << 24) | (p[pos+1] << 16) | (p[pos+2] << 8) | p[pos+3];
        NSUInteger hdr = 8;
        if (sz == 1 && pos + 16 <= n) {
            sz = ((unsigned long long)p[pos+8] << 56) | ((unsigned long long)p[pos+9] << 48) | ((unsigned long long)p[pos+10] << 40) | ((unsigned long long)p[pos+11] << 32)
               | ((unsigned long long)p[pos+12] << 24) | (p[pos+13] << 16) | (p[pos+14] << 8) | p[pos+15];
            hdr = 16;
        }
        if (sz < 8 || pos + sz > n) break;
        if (p[pos+4] == 'm' && p[pos+5] == 'o' && p[pos+6] == 'o' && p[pos+7] == 'v') {
            NSUInteger q = pos + hdr;
            NSUInteger end = (NSUInteger)(pos + sz);
            while (q + 8 <= end) {
                unsigned long long csz = ((unsigned long long)p[q] << 24) | (p[q+1] << 16) | (p[q+2] << 8) | p[q+3];
                if (csz < 8) break;
                if (p[q+4] == 'm' && p[q+5] == 'v' && p[q+6] == 'h' && p[q+7] == 'd') {
                    unsigned char ver = p[q+8];
                    if (ver == 1 && q + 32 <= end) {
                        timescale = ((unsigned long long)p[q+20] << 24) | (p[q+21] << 16) | (p[q+22] << 8) | p[q+23];
                        duration = ((unsigned long long)p[q+24] << 56) | ((unsigned long long)p[q+25] << 48) | ((unsigned long long)p[q+26] << 40) | ((unsigned long long)p[q+27] << 32)
                                 | ((unsigned long long)p[q+28] << 24) | (p[q+29] << 16) | (p[q+30] << 8) | p[q+31];
                    } else if (q + 24 <= end) {
                        timescale = ((unsigned long long)p[q+12] << 24) | (p[q+13] << 16) | (p[q+14] << 8) | p[q+15];
                        duration = ((unsigned long long)p[q+16] << 24) | (p[q+17] << 16) | (p[q+18] << 8) | p[q+19];
                    }
                    break;
                }
                q += (NSUInteger)csz;
            }
            if (timescale > 0) break;
        }
        pos += (NSUInteger)sz;
    }
    if (timescale > 0) return (double)duration / (double)timescale;
    return 0.0;
}

static CMTime gAssetDuration[256]; static id gAssetObj[256]; static int gAssetN = 0;
static CMTime *dw_asset_dur_slot(id o) {
    for (int i = 0; i < gAssetN; i++) if (gAssetObj[i] == o) return &gAssetDuration[i];
    if (gAssetN < 256) { gAssetObj[gAssetN] = o; gAssetDuration[gAssetN] = dw_make_time(0); return &gAssetDuration[gAssetN++]; }
    return &gAssetDuration[0];
}
@implementation AVURLAsset
- (void)setDuration:(CMTime)d { *dw_asset_dur_slot(self) = d; }
- (CMTime)duration { return *dw_asset_dur_slot(self); }
- (BOOL)isPlayable { return YES; }   // compat: facade reports playable (tier2)
- (BOOL)readable { return self.readableFlag; }
- (instancetype)initWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options {
    self = [super init];
    if (self) {
        self.URL = URL ?: [NSURL fileURLWithPath:@"/"];
        self.playableFlag = YES;
        const char *pc = [self.URL pathCString];
        double dur = 0.0;
        BOOL readable = NO;
        if (pc) {
            NSString *path = [NSString stringWithUTF8String:pc];
            NSData *d = [[NSData alloc] initWithContentsOfFile:path];
            if (d && d.length > 0) readable = YES;
            dur = dw_media_duration(d);
        }
        self.playableFlag = readable;
        self.readableFlag = readable;
        self.duration = dw_make_time(dur);
    }
    return self;
}
+ (instancetype)URLAssetWithURL:(NSURL *)URL options:(NSDictionary<NSString *, id> *)options {
    return [[self alloc] initWithURL:URL options:options];
}
@end

@interface AVPlayerItem ()
@property (nonatomic, strong) AVURLAsset *asset;
@property (nonatomic) AVPlayerItemStatus status;
@property (nonatomic) CMTime duration;
@end
@implementation AVPlayerItem
- (instancetype)init { self = [super init]; if (self) { _status = AVPlayerItemStatusReadyToPlay; } return self; }
- (instancetype)initWithAsset:(AVURLAsset *)asset {
    self = [self init];
    if (self) {
        _asset = asset;
        _status = (asset && ![asset readable]) ? AVPlayerItemStatusFailed : AVPlayerItemStatusReadyToPlay;
    }
    return self;
}
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithAsset:[[AVURLAsset alloc] initWithURL:URL options:nil]]; }
+ (instancetype)playerItemWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)playerItemWithAsset:(AVURLAsset *)asset { return [[self alloc] initWithAsset:asset]; }
- (CMTime)duration { return _asset ? _asset.duration : dw_make_time(0); }
- (BOOL)isPlaybackLikelyToKeepUp { return YES; }
- (BOOL)isPlaybackBufferEmpty { return NO; }
@end

@interface AVPlayer ()
@property (nonatomic) float rate;
@property (nonatomic, strong) AVPlayerItem *currentItem;
@property (nonatomic) CMTime currentTime;
@property (nonatomic) AVPlayerStatus status;
@property (nonatomic) float volume;
@property (nonatomic) BOOL muted;
@property (nonatomic) AVPlayerActionAtItemEnd actionAtItemEnd;
@end

// P3.6: playback state side table — seeks, time observers, item status/error.
typedef struct AVPlaybackRec {
    id obj;
    AVPlayerItem *item;
    CMTime time;
    float rate;
    int ended;
    AVPlayerActionAtItemEnd action;
    void *periodicBlock;      // (^)(CMTime) cast to void*
    CMTime periodicInterval;
    int hasPeriodic;
    void *boundaryBlock;      // (^)(void)
    double boundaryTimes[16];
    int nBoundary;
    int token;
} AVPlaybackRec;
static AVPlaybackRec gPB[128]; static int gPBN;
static AVPlaybackRec *pbrec(id o) {
    for (int i = 0; i < gPBN; i++) if (gPB[i].obj == o) return &gPB[i];
    if (gPBN < 128) { AVPlaybackRec *r = &gPB[gPBN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->rate = 0; r->action = AVPlayerActionAtItemEndPause; r->token = 100 + gPBN; return r; }
    return &gPB[0];
}

/* The generated Stubs.c declares notification constants as weak functions;
 * define the real NSNotificationName constant here (strong data symbol wins)
 * so postNotificationName:object:/addObserver:...name: see an NSString. */
NSNotificationName const AVPlayerItemDidPlayToEndTimeNotification = @"AVPlayerItemDidPlayToEndTimeNotification";
NSNotificationName const AVPlayerItemTimeJumpedNotification = @"AVPlayerItemTimeJumpedNotification";

static void dw_av_post_item_ended(AVPlayerItem *item) {
    Class nc = objc_getClass("NSNotificationCenter");
    if (!nc) return;
    SEL dc = sel_registerName("defaultCenter");
    id center = ((id (*)(id, SEL))objc_msgSend)((id)nc, dc);
    NSString *name = AVPlayerItemDidPlayToEndTimeNotification;
    if (!name) name = @"AVPlayerItemDidPlayToEndTimeNotification";
    SEL post = sel_registerName("postNotificationName:object:");
    ((void (*)(id, SEL, id, id))objc_msgSend)(center, post, name, item);
}

@implementation AVPlayer
- (instancetype)init {
    self = [super init];
    if (self) {
        AVPlaybackRec *r = pbrec(self);
        r->item = nil;
        r->time = dw_make_time(0);
        r->rate = 0;
        r->ended = 0;
        r->action = AVPlayerActionAtItemEndPause;
        _volume = 1.0f;
        _status = AVPlayerStatusReadyToPlay;
    }
    return self;
}
- (instancetype)initWithPlayerItem:(AVPlayerItem *)item {
    self = [self init];
    if (self) { pbrec(self)->item = item; }
    return self;
}
- (instancetype)initWithURL:(NSURL *)URL { return [self initWithPlayerItem:[[AVPlayerItem alloc] initWithURL:URL]]; }
+ (instancetype)playerWithURL:(NSURL *)URL { return [[self alloc] initWithURL:URL]; }
+ (instancetype)playerWithPlayerItem:(AVPlayerItem *)item { return [[self alloc] initWithPlayerItem:item]; }

- (AVPlayerItem *)currentItem { return pbrec(self)->item; }
- (void)setCurrentItem:(AVPlayerItem *)item { pbrec(self)->item = item; }

- (float)rate { return pbrec(self)->rate; }
- (void)setRate:(float)r {
    AVPlaybackRec *rec = pbrec(self);
    CMTime dur = rec->item ? [rec->item duration] : dw_make_time(0);
    double dsec = dw_time_secs(dur);
    if (r > 0 && dsec > 0 && dw_time_secs(rec->time) >= dsec - 1e-6) {
        rec->time = dw_make_time(0);    // replay from the start after end
        rec->ended = 0;
    }
    rec->rate = r;
    if (r > 0) rec->ended = 0;
}
- (void)play { [self setRate:1.0f]; }
- (void)playImmediatelyAtRate:(float)r { [self setRate:r]; }
- (void)pause { [self setRate:0.0f]; }
- (AVPlayerTimeControlStatus)timeControlStatus {
    return pbrec(self)->rate > 0 ? AVPlayerTimeControlStatusPlaying : AVPlayerTimeControlStatusPaused;
}
- (AVPlayerStatus)status { return AVPlayerStatusReadyToPlay; }

// ---- time ----
- (CMTime)currentTime { return pbrec(self)->time; }
- (void)_dwSetTime:(CMTime)t { pbrec(self)->time = t; }
- (void)seekToTimeCMTime:(CMTime)time {
    AVPlaybackRec *rec = pbrec(self);
    rec->time = time;
    rec->ended = 0;
}
- (void)seekToTime:(CMTime)time toleranceBefore:(CMTime)b toleranceAfter:(CMTime)a {
    (void)b; (void)a; [self seekToTimeCMTime:time];
}
- (void)seekToTime:(CMTime)time completionHandler:(void (^)(BOOL))handler {
    [self seekToTimeCMTime:time];
    if (handler) handler(YES);
}

// ---- advance simulated playback (used by tests and by time observers) ----
- (void)_dwAdvanceBy:(double)seconds {
    AVPlaybackRec *rec = pbrec(self);
    if (rec->rate <= 0) return;
    double now = dw_time_secs(rec->time) + seconds * rec->rate;
    CMTime dur = rec->item ? [rec->item duration] : dw_make_time(0);
    double dsec = dw_time_secs(dur);
    int hitEnd = 0;
    if (dsec > 0 && now >= dsec) { now = dsec; hitEnd = 1; }
    rec->time = dw_make_time(now);
    // periodic observers
    if (rec->hasPeriodic && rec->periodicBlock) {
        void (^blk)(CMTime) = (__bridge void (^)(CMTime))rec->periodicBlock;
        blk(rec->time);
    }
    if (hitEnd) {
        double prev = now - seconds * rec->rate;
        // boundary observers: fire when a threshold is crossed
        if (rec->boundaryBlock) {
            void (^blk)(void) = (__bridge void (^)(void))rec->boundaryBlock;
            for (int i = rec->nBoundary - 1; i >= 0; i--) {
                double bt = rec->boundaryTimes[i];
                if (prev < bt && now >= bt) { if (getenv("DW_AV_DEBUG")) fprintf(stderr, "[av] boundary hit\n"); blk(); break; }
            }
        }
        if (!rec->ended) {
            rec->ended = 1;
            if (rec->action == AVPlayerActionAtItemEndPause) rec->rate = 0;
            dw_av_post_item_ended(rec->item);
        }
    }
}

// ---- observers ----
- (id)addPeriodicTimeObserverForInterval:(CMTime)interval queue:(id)queue usingBlock:(void (^)(CMTime))block {
    (void)queue;
    AVPlaybackRec *rec = pbrec(self);
    rec->hasPeriodic = 1;
    rec->periodicBlock = (__bridge void *)block;   // caller owns the block for the player's lifetime
    rec->periodicInterval = interval;
    return [NSNumber numberWithInt:rec->token];
}
- (id)addBoundaryTimeObserverForTimes:(NSArray *)times queue:(id)queue usingBlock:(void (^)(void))block {
    (void)queue;
    AVPlaybackRec *rec = pbrec(self);
    rec->nBoundary = 0;
    // NOTE: do not send objectAtIndex: to the array here — the Foundation
    // ObjC bridge resolves it to a stale selector; the array has a fast
    // enumeration helper `objectAt:`.  Use `for (id o in times)` instead.
    for (id o in times) {
        if (rec->nBoundary >= 16) break;
        if ([o isKindOfClass:[NSNumber class]]) rec->boundaryTimes[rec->nBoundary++] = [(NSNumber *)o doubleValue];
    }
    rec->boundaryBlock = (__bridge void *)block;
    return [NSNumber numberWithInt:rec->token + 1];
}
- (void)removeTimeObserver:(id)observer {
    (void)observer;
    AVPlaybackRec *rec = pbrec(self);
    if (rec->periodicBlock == rec->boundaryBlock) { rec->hasPeriodic = 0; rec->periodicBlock = NULL; rec->boundaryBlock = NULL; }
}
- (void)replaceCurrentItemWithPlayerItem:(AVPlayerItem *)item {
    AVPlaybackRec *rec = pbrec(self);
    rec->item = item;
    rec->time = dw_make_time(0);
    rec->ended = 0;
}
- (void)setActionAtItemEnd:(AVPlayerActionAtItemEnd)a { pbrec(self)->action = a; }
- (AVPlayerActionAtItemEnd)actionAtItemEnd { return pbrec(self)->action; }
@end

// ---- AVQueuePlayer -------------------------------------------------------
@implementation AVQueuePlayer
+ (instancetype)queuePlayerWithItems:(NSArray *)items { (void)items; return [[self alloc] init]; }
- (instancetype)initWithItems:(NSArray *)items { (void)items; return [super init]; }
@end
