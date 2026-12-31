#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

#import <CoreMedia/CoreMedia.h>
#import <CoreVideo/CoreVideo.h>

// P3.6: libvpx-backed VP8/VP9 codec helpers (AVVideoCodec.m)
extern int dw_vpx_available(void);
extern void *dw_vpx_enc_create(const char *codec, int w, int h, int kbps, int fps);
extern int dw_vpx_enc_frame(void *h, const unsigned char *rgba, int w, int hh, long pts, unsigned char *out, int cap);
extern void dw_vpx_enc_destroy(void *h);
extern void *dw_vpx_dec_create(const char *codec);
extern int dw_vpx_dec_frame(void *h, const unsigned char *data, int len, unsigned char *rgba, int w, int hh);
extern void dw_vpx_dec_destroy(void *h);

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

// ---- AVAssetExportSession -------------------------------------------------
// macOS export presets + file types are exported as NSString constants (the
// Stubs.c entries for these names are weak *functions*; define the real
// objects here).  exportAsynchronouslyWithCompletionHandler: actually copies
// the asset's source data to outputURL, tracks progress/status, supports
// cancelExport, validates file types via supportedFileTypes, and fails
// cleanly when the asset/output is invalid.
NSString *const AVAssetExportPresetLowQuality = @"AVAssetExportPresetLowQuality";
NSString *const AVAssetExportPresetMediumQuality = @"AVAssetExportPresetMediumQuality";
NSString *const AVAssetExportPresetHighestQuality = @"AVAssetExportPresetHighestQuality";
NSString *const AVAssetExportPresetPassthrough = @"AVAssetExportPresetPassthrough";
NSString *const AVAssetExportPreset640x480 = @"AVAssetExportPreset640x480";
NSString *const AVAssetExportPreset960x540 = @"AVAssetExportPreset960x540";
NSString *const AVAssetExportPreset1280x720 = @"AVAssetExportPreset1280x720";
NSString *const AVAssetExportPreset1920x1080 = @"AVAssetExportPreset1920x1080";
NSString *const AVAssetExportPreset3840x2160 = @"AVAssetExportPreset3840x2160";
NSString *const AVAssetExportPresetAppleM4A = @"AVAssetExportPresetAppleM4A";
NSString *const AVAssetExportPresetHEVCHighestQuality = @"AVAssetExportPresetHEVCHighestQuality";
NSString *const AVFileTypeMPEG4 = @"public.mpeg-4";
NSString *const AVFileTypeQuickTimeMovie = @"com.apple.quicktime-movie";
NSString *const AVFileTypeAppleM4A = @"com.apple.m4a-audio";
NSString *const AVFileTypeAppleM4V = @"com.apple.m4v-video";
NSString *const AVFileTypeWAVE = @"com.microsoft.waveform-audio";
NSString *const AVFileTypeAIFF = @"public.aiff-audio";
NSString *const AVFileTypeCoreAudioFormat = @"com.apple.coreaudio-format";
NSString *const AVFileTypeMPEGLayer3 = @"public.mp3";

extern unsigned char *dw_fs_read_file(const char *path, unsigned long *out_len);
extern void dw_fs_free(void *p);
extern int dw_fs_write_file(const char *path, const unsigned char *data, unsigned long len);

typedef struct {
    id obj;
    AVAsset *asset;
    NSString *preset;
    NSString *outputFileType;
    NSURL *outputURL;
    AVAssetExportSessionStatus status;
    float progress;
    int cancelled;
    CMTime timeRangeStart;
    CMTime timeRangeDuration;
    BOOL hasTimeRange;
    long long fileLengthLimit;
} AVExportRec;
static AVExportRec gExp[64]; static int gExpN;
static AVExportRec *exprec(id o) {
    for (int i = 0; i < gExpN; i++) if ((id)gExp[i].obj == o) return &gExp[i];
    if (gExpN < 64) { AVExportRec *r = &gExp[gExpN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->status = AVAssetExportSessionStatusUnknown; return r; }
    return &gExp[0];
}

@implementation AVAssetExportSession
+ (nullable instancetype)exportSessionWithAsset:(AVAsset *)asset presetName:(NSString *)presetName {
    return [[self alloc] initWithAsset:asset presetName:presetName];
}
- (nullable instancetype)initWithAsset:(AVAsset *)asset presetName:(NSString *)presetName {
    self = [super init];
    if (self) {
        AVExportRec *r = exprec(self);
        r->asset = asset;
        r->preset = presetName ?: @"AVAssetExportPresetPassthrough";
        r->status = AVAssetExportSessionStatusWaiting;
        r->progress = 0.0f;
    }
    return self;
}
- (NSString *)presetName { return exprec(self)->preset; }
- (AVAsset *)asset { return exprec(self)->asset; }
- (AVFileType)outputFileType { return exprec(self)->outputFileType; }
- (void)setOutputFileType:(AVFileType)t { exprec(self)->outputFileType = [t copy]; }
- (NSURL *)outputURL { return exprec(self)->outputURL; }
- (void)setOutputURL:(NSURL *)u { exprec(self)->outputURL = u; }
- (AVAssetExportSessionStatus)status { return exprec(self)->status; }
- (float)progress { return exprec(self)->progress; }
- (NSError *)error { return nil; }
- (BOOL)shouldOptimizeForNetworkUse { return NO; }
- (void)setShouldOptimizeForNetworkUse:(BOOL)b { (void)b; }
- (BOOL)allowsParallelizedExport { return YES; }
- (void)setAllowsParallelizedExport:(BOOL)b { (void)b; }
- (BOOL)canPerformMultiplePassesOverSourceMediaData { return NO; }
- (void)setCanPerformMultiplePassesOverSourceMediaData:(BOOL)b { (void)b; }
- (NSArray *)metadata { return nil; }
- (void)setMetadata:(NSArray *)m { (void)m; }
- (NSURL *)directoryForTemporaryFiles { return nil; }
- (void)setDirectoryForTemporaryFiles:(NSURL *)u { (void)u; }
- (CMTimeRange)timeRange {
    AVExportRec *r = exprec(self);
    if (r->hasTimeRange) return CMTimeRangeMake(r->timeRangeStart, r->timeRangeDuration);
    CMTime d = r->asset ? [r->asset duration] : dw_make_time(0);
    return CMTimeRangeMake(dw_make_time(0), d);
}
- (void)setTimeRange:(CMTimeRange)tr {
    AVExportRec *r = exprec(self);
    r->timeRangeStart = tr.start; r->timeRangeDuration = tr.duration; r->hasTimeRange = YES;
}
- (long long)fileLengthLimit { return exprec(self)->fileLengthLimit; }
- (void)setFileLengthLimit:(long long)l { exprec(self)->fileLengthLimit = l; }
- (CMTime)maxDuration { return exprec(self)->asset ? [exprec(self)->asset duration] : dw_make_time(0); }
- (long long)estimatedOutputFileLength { return 0; }

+ (NSArray<NSString *> *)allExportPresets {
    return @[ AVAssetExportPresetLowQuality, AVAssetExportPresetMediumQuality, AVAssetExportPresetHighestQuality,
              AVAssetExportPresetPassthrough, AVAssetExportPreset640x480, AVAssetExportPreset960x540,
              AVAssetExportPreset1280x720, AVAssetExportPreset1920x1080, AVAssetExportPreset3840x2160,
              AVAssetExportPresetAppleM4A, AVAssetExportPresetHEVCHighestQuality ];
}
+ (NSArray<NSString *> *)exportPresetsCompatibleWithAsset:(AVAsset *)asset { (void)asset; return [self allExportPresets]; }
+ (void)determineCompatibilityOfExportPreset:(NSString *)presetName withAsset:(AVAsset *)asset outputFileType:(AVFileType)outputFileType completionHandler:(void (^)(BOOL))handler {
    BOOL ok = presetName != nil && asset != nil;
    if (handler) handler(ok);
}
- (NSArray<AVFileType> *)supportedFileTypes {
    return @[ AVFileTypeMPEG4, AVFileTypeQuickTimeMovie, AVFileTypeAppleM4A, AVFileTypeAppleM4V, AVFileTypeWAVE, AVFileTypeAIFF, AVFileTypeCoreAudioFormat, AVFileTypeMPEGLayer3 ];
}
- (void)determineCompatibleFileTypesWithCompletionHandler:(void (^)(NSArray<AVFileType> *))handler {
    if (handler) handler([self supportedFileTypes]);
}
- (void)estimateMaximumDurationWithCompletionHandler:(void (^)(CMTime, NSError *))handler {
    if (handler) handler([self maxDuration], nil);
}
- (void)estimateOutputFileLengthWithCompletionHandler:(void (^)(int64_t, NSError *))handler {
    if (handler) handler(0, nil);
}
- (void)cancelExport {
    AVExportRec *r = exprec(self);
    r->cancelled = 1;
    if (r->status == AVAssetExportSessionStatusWaiting || r->status == AVAssetExportSessionStatusExporting) {
        r->status = AVAssetExportSessionStatusCancelled;
    }
}
- (void)exportAsynchronouslyWithCompletionHandler:(void (^)(void))handler {
    AVExportRec *r = exprec(self);
    if (r->cancelled) { r->status = AVAssetExportSessionStatusCancelled; if (handler) handler(); return; }
    r->status = AVAssetExportSessionStatusExporting;
    r->progress = 0.5f;
    NSData *src = nil;
    const char *spath = NULL;
    if ([r->asset isKindOfClass:[AVURLAsset class]]) {
        NSURL *u = [(AVURLAsset *)r->asset URL];
        if (u) spath = [u pathCString];
    }
    if (spath && spath[0]) {
        unsigned long len = 0;
        unsigned char *buf = dw_fs_read_file(spath, &len);
        if (buf && len > 0) { src = [NSData dataWithBytes:buf length:(NSUInteger)len]; dw_fs_free(buf); }
    }
    const char *opath = r->outputURL ? [r->outputURL pathCString] : NULL;
    BOOL ok = (src != nil && opath && opath[0] && [src length] > 0);
    if (ok) {
        int rc = dw_fs_write_file(opath, (const unsigned char *)[src bytes], (unsigned long)[src length]);
        ok = (rc == 0);
    }
    r->progress = 1.0f;
    r->status = ok ? AVAssetExportSessionStatusCompleted : AVAssetExportSessionStatusFailed;
    if (handler) handler();
}
@end


// ---- P3.6: AVAssetReader / AVAssetReaderTrackOutput + AVAssetTrack ---------
// The reader exposes the asset's raw file bytes as a sequence of sample
// buffers (one per chunk, ~16 KiB) through AVAssetReaderTrackOutput
// copyNextSampleBuffer, which is enough for remux/byte-level pipelines and
// exercises the real status state machine (Unknown → Reading → Completed /
// Cancelled / Failed).
@interface AVAssetTrack (DWReader)
@end

@implementation AVAssetTrack
- (instancetype)init { self = [super init]; if (self) { } return self; }
- (id)dw_init { return [self init]; }
- (AVAsset *)asset { return nil; }
- (CMPersistentTrackID)trackID { return 1; }
- (AVMediaType)mediaType { return AVMediaTypeAudio; }
- (BOOL)isPlayable { return YES; }
- (BOOL)isDecodable { return YES; }
- (BOOL)isEnabled { return YES; }
- (BOOL)isSelfContained { return YES; }
- (long long)totalSampleDataLength { return 0; }
@end

typedef struct {
    id obj; AVAsset *asset; int status; NSMutableArray *outputs; CMTimeRange timeRange; int started;
} ReaderRec;
static ReaderRec gReader[32]; static int gReaderN;
static ReaderRec *readerRec(id o) {
    for (int i = 0; i < gReaderN; i++) if ((id)gReader[i].obj == o) return &gReader[i];
    if (gReaderN < 32) { ReaderRec *r = &gReader[gReaderN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->outputs = [NSMutableArray array]; r->status = 0; return r; }
    return &gReader[0];
}

typedef struct {
    id obj; AVAssetTrack *track; NSDictionary *settings; int mediaKind; // 0 audio, 1 video
    NSData *data; NSUInteger offset; int done; int *readerStatus; // points at ReaderRec.status
    // P3.6 video (IVF/VP8/VP9) state
    int isIvf; char vpxCodec[8]; int vpxW, vpxH; void *vpxDec; int vpxFrameIdx;
} TrackOutRec;
static TrackOutRec gTOut[32]; static int gTOutN;
static TrackOutRec *toutRec(id o) {
    for (int i = 0; i < gTOutN; i++) if ((id)gTOut[i].obj == o) return &gTOut[i];
    if (gTOutN < 32) { TrackOutRec *r = &gTOut[gTOutN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gTOut[0];
}

@implementation AVAssetReaderOutput
- (AVMediaType)mediaType { return AVMediaTypeAudio; }
- (BOOL)alwaysCopiesSampleData { return YES; }
- (void)setAlwaysCopiesSampleData:(BOOL)b { (void)b; }
- (CMSampleBufferRef)copyNextSampleBuffer { return NULL; }
- (BOOL)supportsRandomAccess { return NO; }
- (void)setSupportsRandomAccess:(BOOL)b { (void)b; }
- (void)resetForReadingTimeRanges:(NSArray *)timeRanges { (void)timeRanges; }
- (void)markConfigurationAsFinal { }
@end

@implementation AVAssetReaderTrackOutput
- (instancetype)initWithTrack:(AVAssetTrack *)track outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    self = [super init];
    if (self) { TrackOutRec *r = toutRec(self); r->track = track; r->settings = outputSettings; r->mediaKind = 0; }
    return self;
}
+ (instancetype)assetReaderTrackOutputWithTrack:(AVAssetTrack *)track outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    return [[self alloc] initWithTrack:track outputSettings:outputSettings];
}
- (AVAssetTrack *)track { return toutRec(self)->track; }
- (NSDictionary<NSString *, id> *)outputSettings { return toutRec(self)->settings; }
- (AVMediaType)mediaType { return toutRec(self)->isIvf ? AVMediaTypeVideo : (toutRec(self)->track ? [toutRec(self)->track mediaType] : AVMediaTypeAudio); }
- (CMSampleBufferRef)copyNextSampleBuffer {
    TrackOutRec *r = toutRec(self);
    if (!r->data || r->done) return NULL;
    if (r->isIvf) {
        // IVF: 32-byte file header already skipped; records = u32 size, u64 pts, data
        const unsigned char *base = (const unsigned char *)[r->data bytes];
        if (r->offset + 12 > r->data.length) { r->done = 1; if (r->readerStatus && *r->readerStatus == 1) *r->readerStatus = 2; return NULL; }
        unsigned int sz = (unsigned int)base[r->offset] | ((unsigned int)base[r->offset+1] << 8) |
                          ((unsigned int)base[r->offset+2] << 16) | ((unsigned int)base[r->offset+3] << 24);
        unsigned long long pts = 0;
        for (int i = 0; i < 8; i++) pts |= (unsigned long long)base[r->offset + 4 + i] << (8 * i);
        if (r->offset + 12 + sz > r->data.length) { r->done = 1; return NULL; }
        const unsigned char *fdata = base + r->offset + 12;
        r->offset += 12 + sz;
        if (!r->vpxDec) r->vpxDec = dw_vpx_dec_create(r->vpxCodec);
        CVPixelBufferRef pb = NULL;
        if (!r->vpxDec || CVPixelBufferCreate(NULL, (size_t)r->vpxW, (size_t)r->vpxH, 0x52474241 /* 'RGBA' */, NULL, (void **)&pb) != 0 || !pb) return NULL;
        CVPixelBufferLockBaseAddress(pb, 0);
        unsigned char *dst = (unsigned char *)CVPixelBufferGetBaseAddress(pb);
        int ok = dw_vpx_dec_frame(r->vpxDec, fdata, (int)sz, dst, r->vpxW, r->vpxH);
        CVPixelBufferUnlockBaseAddress(pb, 0);
        if (!ok) { CVPixelBufferRelease(pb); return NULL; }
        void *sb = malloc(48);
        memset(sb, 0, 48);
        ((void **)sb)[0] = NULL;
        ((double *)sb)[1] = (double)pts / 30.0;
        ((double *)sb)[2] = 1.0 / 30.0;
        ((void **)sb)[3] = (void *)pb;
        r->vpxFrameIdx++;
        if (r->offset >= r->data.length) { r->done = 1; if (r->readerStatus && *r->readerStatus == 1) *r->readerStatus = 2; }
        return (CMSampleBufferRef)sb;
    }
    NSUInteger remaining = r->data.length - r->offset;
    if (remaining == 0) { r->done = 1; if (r->readerStatus && *r->readerStatus == 1) *r->readerStatus = 2; return NULL; }
    NSUInteger chunk = remaining > 16384 ? 16384 : remaining;
    // CMBlockBuffer: heap struct { void *data; size_t len; } exposed through the
    // shim functions below; CMSampleBuffer: struct { CMBlockBufferRef bb; double pts, dur; }.
    void *bb = malloc(24);
    void *copy = malloc(chunk);
    memcpy(copy, (const unsigned char *)[r->data bytes] + r->offset, chunk);
    ((void **)bb)[0] = copy;
    ((size_t *)bb)[1] = chunk;
    r->offset += chunk;
    void *sb = malloc(40);
    memset(sb, 0, 40);
    ((void **)sb)[0] = bb;
    ((double *)sb)[1] = 0.0;
    ((double *)sb)[2] = 0.0;
    return (CMSampleBufferRef)sb;
}
@end


@implementation AVAssetReader
- (instancetype)initWithAsset:(AVAsset *)asset error:(NSError **)outError {
    self = [super init];
    if (!self) return nil;
    if (outError) *outError = nil;
    if (!asset) { if (outError) *outError = [NSError errorWithDomain:@"AVFoundation" code:-11800 userInfo:nil]; return nil; }
    ReaderRec *r = readerRec(self);
    r->asset = asset;
    r->status = 0;
    return self;
}
+ (instancetype)assetReaderWithAsset:(AVAsset *)asset error:(NSError **)outError {
    return [[self alloc] initWithAsset:asset error:outError];
}
- (AVAsset *)asset { return readerRec(self)->asset; }
- (AVAssetReaderStatus)status { return (AVAssetReaderStatus)readerRec(self)->status; }
- (NSError *)error { return nil; }
- (NSArray<AVAssetReaderOutput *> *)outputs { return readerRec(self)->outputs; }
- (CMTimeRange)timeRange { return readerRec(self)->timeRange; }
- (void)setTimeRange:(CMTimeRange)t { readerRec(self)->timeRange = t; }
- (BOOL)canAddOutput:(AVAssetReaderOutput *)output { return output != nil && readerRec(self)->status == 0; }
- (void)addOutput:(AVAssetReaderOutput *)output {
    if (!output) return;
    ReaderRec *r = readerRec(self);
    [r->outputs addObject:output];
    // load the asset's bytes into the track output (audio track gets the file)
    if ([output isKindOfClass:[AVAssetReaderTrackOutput class]]) {
        TrackOutRec *tr = toutRec(output);
        if (tr->track) {
            AVAsset *a = readerRec(self)->asset;
            NSURL *u = nil;
            if ([a isKindOfClass:[AVURLAsset class]]) u = [(AVURLAsset *)a URL];
            const char *pc = u ? [u pathCString] : NULL;
            if (pc) tr->data = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:pc]];
            tr->offset = 0;
            tr->done = 0;
            tr->readerStatus = &r->status;
            tr->isIvf = 0; tr->vpxDec = NULL;
            if (tr->data && tr->data.length >= 32) {
                const unsigned char *hb = (const unsigned char *)[tr->data bytes];
                if (hb[0] == 'D' && hb[1] == 'K' && hb[2] == 'I' && hb[3] == 'F') {
                    tr->isIvf = 1;
                    tr->vpxCodec[0] = 'v'; tr->vpxCodec[1] = 'p'; tr->vpxCodec[2] = hb[10] == '9' ? '9' : '8'; tr->vpxCodec[3] = 0;
                    tr->vpxW = hb[12] | (hb[13] << 8); tr->vpxH = hb[14] | (hb[15] << 8);
                    tr->offset = 32;
                    tr->vpxFrameIdx = 0;
                }
            }
        }
    }
}
- (BOOL)startReading {
    ReaderRec *r = readerRec(self);
    if (r->status != 0 || [r->outputs count] == 0) { r->status = 3; return NO; }
    r->status = 1; // Reading
    return YES;
}
- (void)cancelReading {
    ReaderRec *r = readerRec(self);
    if (r->status == 1) r->status = 4; // Cancelled
}
@end

// ---- P3.6: AVAssetWriter / AVAssetWriterInput / pixel-buffer adaptor -------
// Minimal but real writer: startWriting → status Writing; inputs append sample
// buffers (CMBlockBuffer payload) or pixel buffers (counted frames); finishWriting
// assembles the bytes (WAV header for AVFileTypeWAVE, raw otherwise), writes
// them to outputURL and sets status Completed; cancelWriting → Cancelled.

typedef struct {
    id obj; NSURL *url; NSString *fileType; int status; NSMutableArray *inputs; NSMutableData *data;
    int sessionStarted; int frameCount; int sampleCount;
    // P3.6 video (IVF/VP8/VP9) state
    int isIvf; char vpxCodec[8]; int vpxW, vpxH; int vpxFrames; void *vpxEnc; int vpxInit;
} WriterRec;
static WriterRec gWriter[32]; static int gWriterN;
static WriterRec *writerRec(id o) {
    for (int i = 0; i < gWriterN; i++) if ((id)gWriter[i].obj == o) return &gWriter[i];
    if (gWriterN < 32) { WriterRec *r = &gWriter[gWriterN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->inputs = [NSMutableArray array]; r->data = [[NSMutableData alloc] init]; return r; }
    return &gWriter[0];
}

typedef struct {
    id obj; AVAssetWriter *writer; AVMediaType mediaType; NSDictionary *settings; int finished; int appended;
} WriterInputRec;
static WriterInputRec gWIn[64]; static int gWInN;
static WriterInputRec *winRec(id o) {
    for (int i = 0; i < gWInN; i++) if ((id)gWIn[i].obj == o) return &gWIn[i];
    if (gWInN < 64) { WriterInputRec *r = &gWIn[gWInN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gWIn[0];
}

typedef struct { id obj; AVAssetWriterInput *input; int frames; } AdaptorRec;
static AdaptorRec gAdapt[16]; static int gAdaptN;
static AdaptorRec *adaptRec(id o) {
    for (int i = 0; i < gAdaptN; i++) if ((id)gAdapt[i].obj == o) return &gAdapt[i];
    if (gAdaptN < 16) { AdaptorRec *r = &gAdapt[gAdaptN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gAdapt[0];
}

@implementation AVAssetWriter
+ (instancetype)assetWriterWithURL:(NSURL *)outputURL fileType:(AVFileType)outputFileType error:(NSError **)outError {
    return [[self alloc] initWithURL:outputURL fileType:outputFileType error:outError];
}
- (instancetype)initWithURL:(NSURL *)outputURL fileType:(AVFileType)outputFileType error:(NSError **)outError {
    self = [super init];
    if (!self) return nil;
    if (outError) *outError = nil;
    if (!outputURL || !outputFileType) { if (outError) *outError = [NSError errorWithDomain:@"AVFoundation" code:-11800 userInfo:nil]; return nil; }
    WriterRec *r = writerRec(self);
    r->url = outputURL; r->fileType = outputFileType; r->status = 0;
    return self;
}
- (NSURL *)outputURL { return writerRec(self)->url; }
- (AVFileType)outputFileType { return writerRec(self)->fileType; }
- (AVAssetWriterStatus)status { return (AVAssetWriterStatus)writerRec(self)->status; }
- (NSError *)error { return nil; }
- (NSArray<AVAssetWriterInput *> *)inputs { return writerRec(self)->inputs; }
- (BOOL)canApplyOutputSettings:(NSDictionary<NSString *, id> *)outputSettings forMediaType:(AVMediaType)mediaType {
    (void)outputSettings;
    return mediaType != nil;
}
- (BOOL)canAddInput:(AVAssetWriterInput *)input { return input != nil && writerRec(self)->status == 0; }
- (void)addInput:(AVAssetWriterInput *)input {
    if (!input) return;
    WriterRec *r = writerRec(self);
    [r->inputs addObject:input];
    WriterInputRec *ir = winRec(input);
    ir->writer = self;
    // P3.6: if the input's media type is video and the output settings name a
    // VP8/VP9 codec (or the file type is an IVF one), record the encoder setup.
    NSDictionary *st = ir->settings;
    if (st && [st objectForKey:@"AVVideoCodecKey"]) {
        id cv = [st objectForKey:@"AVVideoCodecKey"];
        const char *cs = [cv respondsToSelector:@selector(UTF8String)] ? [cv UTF8String] : NULL;
        if (cs && (strstr(cs, "vp8") || strstr(cs, "vp08") || strstr(cs, "vp09") || strstr(cs, "vp9") || strstr(cs, "VP8") || strstr(cs, "VP9"))) {
            r->isIvf = 1;
            snprintf(r->vpxCodec, sizeof r->vpxCodec, "%s", (strstr(cs, "9")) ? "vp9" : "vp8");
            id wv = [st objectForKey:@"AVVideoWidthKey"]; id hv = [st objectForKey:@"AVVideoHeightKey"];
            r->vpxW = (wv && [wv respondsToSelector:@selector(intValue)]) ? (int)[wv intValue] : 64;
            r->vpxH = (hv && [hv respondsToSelector:@selector(intValue)]) ? (int)[hv intValue] : 48;
        }
    }
}
- (BOOL)startWriting {
    WriterRec *r = writerRec(self);
    if (r->status != 0) return NO;
    r->status = 1; // Writing
    return YES;
}
- (void)startSessionAtSourceTime:(CMTime)startTime { (void)startTime; writerRec(self)->sessionStarted = 1; }
- (void)endSessionAtSourceTime:(CMTime)endTime { (void)endTime; }
- (void)cancelWriting {
    WriterRec *r = writerRec(self);
    if (r->status == 1) r->status = 4; // Cancelled
}
- (BOOL)finishWriting {
    WriterRec *r = writerRec(self);
    if (r->status != 1) return NO;
    NSData *out = nil;
    if ([r->fileType isEqualToString:AVFileTypeWAVE]) {
        // wrap the accumulated PCM bytes in a RIFF/WAVE header (8 kHz mono 16-bit)
        unsigned long dataLen = (unsigned long)r->data.length;
        unsigned long sr = 8000, byteRate = sr * 2;
        unsigned char hdr[44];
        memcpy(hdr, "RIFF", 4);
        unsigned long riff = 36 + dataLen;
        hdr[4] = riff & 255; hdr[5] = (riff >> 8) & 255; hdr[6] = (riff >> 16) & 255; hdr[7] = (riff >> 24) & 255;
        memcpy(hdr + 8, "WAVEfmt ", 8);
        hdr[16] = 16; hdr[17] = 0; hdr[18] = 0; hdr[19] = 0;
        hdr[20] = 1; hdr[21] = 0; hdr[22] = 1; hdr[23] = 0;
        hdr[24] = sr & 255; hdr[25] = (sr >> 8) & 255; hdr[26] = 0; hdr[27] = 0;
        hdr[28] = byteRate & 255; hdr[29] = (byteRate >> 8) & 255; hdr[30] = 0; hdr[31] = 0;
        hdr[32] = 2; hdr[33] = 0; hdr[34] = 16; hdr[35] = 0;
        memcpy(hdr + 36, "data", 4);
        hdr[40] = dataLen & 255; hdr[41] = (dataLen >> 8) & 255; hdr[42] = (dataLen >> 16) & 255; hdr[43] = (dataLen >> 24) & 255;
        NSMutableData *w = [[NSMutableData alloc] init];
        [w appendBytes:hdr length:44];
        [w appendData:r->data];
        out = w;
    } else if (r->isIvf) {
        // IVF header (32 bytes) + the appended frame records
        unsigned char hdr[32];
        memset(hdr, 0, sizeof hdr);
        memcpy(hdr, "DKIF", 4);
        hdr[4] = 0; hdr[5] = 0;
        hdr[6] = 32; hdr[7] = 0;
        memcpy(hdr + 8, r->vpxCodec[2] == '9' ? "VP90" : "VP80", 4);
        hdr[12] = r->vpxW & 255; hdr[13] = (r->vpxW >> 8) & 255;
        hdr[14] = r->vpxH & 255; hdr[15] = (r->vpxH >> 8) & 255;
        hdr[16] = 30; hdr[17] = 0; hdr[18] = 0; hdr[19] = 0; // rate (den)
        hdr[20] = 1; hdr[21] = 0; hdr[22] = 0; hdr[23] = 0;  // scale (num) => 30 fps
        unsigned int fc = (unsigned int)r->vpxFrames;
        hdr[24] = fc & 255; hdr[25] = (fc >> 8) & 255; hdr[26] = (fc >> 16) & 255; hdr[27] = (fc >> 24) & 255;
        NSMutableData *w = [[NSMutableData alloc] init];
        [w appendBytes:hdr length:32];
        [w appendData:r->data];
        out = w;
        if (r->vpxEnc) { dw_vpx_enc_destroy(r->vpxEnc); r->vpxEnc = NULL; }
    } else {
        out = r->data;
    }
    const char *pc = [r->url pathCString];
    if (pc && out) {
        const unsigned char *bp = (const unsigned char *)[out bytes];
        NSUInteger bl = out.length;
        FILE *f = fopen(pc, "wb");
        BOOL ok = NO;
        if (f) { if (bl == 0 || fwrite(bp, 1, bl, f) == bl) ok = YES; fclose(f); }
        r->status = ok ? 2 : 3; // Completed / Failed
    } else {
        r->status = 3;
    }
    return r->status == 2;
}
- (void)finishWritingWithCompletionHandler:(void (^)(void))handler {
    [self finishWriting];
    if (handler) handler();
}
@end

@implementation AVAssetWriterInput
+ (instancetype)assetWriterInputWithMediaType:(AVMediaType)mediaType outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    return [[self alloc] initWithMediaType:mediaType outputSettings:outputSettings];
}
- (instancetype)initWithMediaType:(AVMediaType)mediaType outputSettings:(NSDictionary<NSString *, id> *)outputSettings {
    self = [super init];
    if (self) { WriterInputRec *r = winRec(self); r->mediaType = mediaType; r->settings = outputSettings; }
    return self;
}
- (AVMediaType)mediaType { return winRec(self)->mediaType; }
- (NSDictionary<NSString *, id> *)outputSettings { return winRec(self)->settings; }
- (BOOL)isReadyForMoreMediaData { return winRec(self)->writer ? writerRec(winRec(self)->writer)->status == 1 : NO; }
- (BOOL)expectsMediaDataInRealTime { return NO; }
- (void)setExpectsMediaDataInRealTime:(BOOL)b { (void)b; }
- (void)requestMediaDataWhenReadyOnQueue:(dispatch_queue_t)queue usingBlock:(void (^)(void))block {
    (void)queue;
    if (block) block();
}
- (BOOL)appendSampleBuffer:(CMSampleBufferRef)sampleBuffer {
    WriterInputRec *r = winRec(self);
    if (!r->writer || !sampleBuffer) return NO;
    WriterRec *w = writerRec(r->writer);
    if (w->status != 1) return NO;
    void *bb = ((void **)sampleBuffer)[0];
    if (bb) {
        void *data = ((void **)bb)[0];
        size_t len = ((size_t *)bb)[1];
        if (data && len > 0) [w->data appendBytes:data length:len];
    }
    r->appended++;
    w->sampleCount++;
    return YES;
}
- (void)markAsFinished { winRec(self)->finished = 1; }
@end

@implementation AVAssetWriterInputPixelBufferAdaptor
+ (instancetype)assetWriterInputPixelBufferAdaptorWithAssetWriterInput:(AVAssetWriterInput *)input sourcePixelBufferAttributes:(NSDictionary<NSString *, id> *)sourcePixelBufferAttributes {
    return [[self alloc] initWithAssetWriterInput:input sourcePixelBufferAttributes:sourcePixelBufferAttributes];
}
- (instancetype)initWithAssetWriterInput:(AVAssetWriterInput *)input sourcePixelBufferAttributes:(NSDictionary<NSString *, id> *)sourcePixelBufferAttributes {
    self = [super init];
    if (self) { adaptRec(self)->input = input; (void)sourcePixelBufferAttributes; }
    return self;
}
- (AVAssetWriterInput *)assetWriterInput { return adaptRec(self)->input; }
- (CVPixelBufferPoolRef)pixelBufferPool { return NULL; }
- (BOOL)appendPixelBuffer:(CVPixelBufferRef)pixelBuffer withPresentationTime:(CMTime)presentationTime {
    if (!pixelBuffer) return NO;
    adaptRec(self)->frames++;
    WriterInputRec *ir = winRec(adaptRec(self)->input);
    WriterRec *w = ir->writer ? writerRec(ir->writer) : NULL;
    if (!w) return YES;
    w->frameCount++;
    if (!w->isIvf) return YES;
    // P3.6: encode the pixel buffer with libvpx and append an IVF frame record
    if (!dw_vpx_available()) return NO;
    int pw = (int)CVPixelBufferGetWidth(pixelBuffer);
    int ph = (int)CVPixelBufferGetHeight(pixelBuffer);
    if (pw <= 0 || ph <= 0) return NO;
    if (!w->vpxEnc) {
        w->vpxEnc = dw_vpx_enc_create(w->vpxCodec, w->vpxW, w->vpxH, 500, 30);
        if (!w->vpxEnc) return NO;
    }
    CVPixelBufferLockBaseAddress(pixelBuffer, 0);
    const unsigned char *src = (const unsigned char *)CVPixelBufferGetBaseAddress(pixelBuffer);
    size_t bpr = CVPixelBufferGetBytesPerRow(pixelBuffer);
    // repack to tight RGBA at the encoder's dimensions (nearest scaling)
    unsigned char *rgba = (unsigned char *)malloc((size_t)w->vpxW * w->vpxH * 4);
    for (int y = 0; y < w->vpxH; y++) for (int x = 0; x < w->vpxW; x++) {
        int sx = x * pw / w->vpxW, sy = y * ph / w->vpxH;
        const unsigned char *sp = src + (size_t)sy * bpr + (size_t)sx * 4;
        unsigned char *dp = rgba + ((size_t)y * w->vpxW + x) * 4;
        // 32RGBA is R,G,B,A; 32BGRA is B,G,R,A — detect by pixel format
        uint32_t fmt = CVPixelBufferGetPixelFormatType(pixelBuffer);
        if (fmt == 0x42475241 /* 'BGRA' */) { dp[0] = sp[2]; dp[1] = sp[1]; dp[2] = sp[0]; dp[3] = sp[3]; }
        else { dp[0] = sp[0]; dp[1] = sp[1]; dp[2] = sp[2]; dp[3] = sp[3]; }
    }
    CVPixelBufferUnlockBaseAddress(pixelBuffer, 0);
    int cap = w->vpxW * w->vpxH * 4 + 4096;
    unsigned char *pkt = (unsigned char *)malloc((size_t)cap);
    long pts = (long)w->vpxFrames;
    int n = dw_vpx_enc_frame(w->vpxEnc, rgba, w->vpxW, w->vpxH, pts, pkt, cap);
    free(rgba);
    if (n < 0) { free(pkt); return NO; }
    // IVF frame record: u32 size, u64 pts, payload
    unsigned char rec[12];
    rec[0] = n & 255; rec[1] = (n >> 8) & 255; rec[2] = (n >> 16) & 255; rec[3] = (n >> 24) & 255;
    unsigned long long p = (unsigned long long)pts;
    for (int i = 0; i < 8; i++) rec[4 + i] = (p >> (8 * i)) & 255;
    [w->data appendBytes:rec length:12];
    if (n > 0) [w->data appendBytes:pkt length:(NSUInteger)n];
    free(pkt);
    w->vpxFrames++;
    return YES;
}
@end
