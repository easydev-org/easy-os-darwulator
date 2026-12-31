// P3.6 AVFAudio: AVAudioPlayer state machine (URL/Data init, WAV duration,
// prepareToPlay, play/pause/stop, currentTime, numberOfLoops, volume/rate/pan,
// delegate audioPlayerDidFinishPlaying:successfully:) with an internal clock
// advanced by -_dwAdvanceBy: (non-Apple, used by the modern/media gate).
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

@interface NSString (DWAP)
- (const char *)UTF8String;
- (BOOL)isEqualToString:(NSString *)s;
@end
@interface NSURL (DWAP)
- (const char *)pathCString;
@end
@interface NSData (DWAP)
+ (id)dataWithContentsOfFile:(NSString *)path;
- (NSUInteger)length;
- (const void *)bytes;
@end

// WAV duration (seconds) from a RIFF/WAVE buffer.
static double dw_ap_wav_duration(const unsigned char *p, NSUInteger n) {
    if (!p || n < 12) return 0.0;
    if (!(p[0] == 'R' && p[1] == 'I' && p[2] == 'F' && p[3] == 'F' && p[8] == 'W' && p[9] == 'A' && p[10] == 'V' && p[11] == 'E')) return 0.0;
    NSUInteger pos = 12;
    unsigned long byte_rate = 0, data_size = 0;
    while (pos + 8 <= n) {
        unsigned long sz = p[pos+4] | (p[pos+5] << 8) | (p[pos+6] << 16) | ((unsigned long)p[pos+7] << 24);
        if (p[pos] == 'f' && p[pos+1] == 'm' && p[pos+2] == 't' && p[pos+3] == ' ' && pos + 20 <= n)
            byte_rate = p[pos+16] | (p[pos+17] << 8) | (p[pos+18] << 16) | ((unsigned long)p[pos+19] << 24);
        else if (p[pos] == 'd' && p[pos+1] == 'a' && p[pos+2] == 't' && p[pos+3] == 'a')
            data_size = sz;
        pos += 8 + sz + (sz & 1);
    }
    return (byte_rate > 0 && data_size > 0) ? (double)data_size / (double)byte_rate : 0.0;
}

typedef struct {
    id obj;
    NSURL *url;
    NSData *data;
    double duration;
    double currentTime;
    double volume;
    double rate;
    double pan;
    float deviceCurrentTime;
    NSInteger numberOfLoops;
    int playing;
    int prepared;
    int enableRate;
    int metering;
    int finished;
    id delegate;
} APRec;
static APRec gAP[128]; static int gAPN;
static APRec *aprec(id o) {
    for (int i = 0; i < gAPN; i++) if (gAP[i].obj == o) return &gAP[i];
    if (gAPN < 128) { APRec *r = &gAP[gAPN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->volume = 1.0; r->rate = 1.0; return r; }
    return &gAP[0];
}


@implementation AVAudioPlayer
- (instancetype)init {
    self = [super init];
    if (self) aprec(self);
    return self;
}
- (instancetype)initWithContentsOfURL:(NSURL *)url error:(NSError **)outError {
    self = [super init];
    if (self) {
        APRec *r = aprec(self);
        r->url = url;
        double dur = 0.0;
        if (url) {
            const char *path = [url pathCString];
            if (path && path[0]) {
                NSData *d = [NSData dataWithContentsOfFile:[NSString stringWithUTF8String:path]];
                if (d && [d length] > 0) { r->data = d; dur = dw_ap_wav_duration((const unsigned char *)[d bytes], [d length]); }
            }
        }
        r->duration = dur;
        if (outError) *outError = nil;
    }
    return self;
}
- (instancetype)initWithContentsOfURL:(NSURL *)url fileTypeHint:(NSString *)uti error:(NSError **)outError {
    return [self initWithContentsOfURL:url error:outError];
}
- (instancetype)initWithData:(NSData *)data error:(NSError **)outError {
    self = [super init];
    if (self) {
        APRec *r = aprec(self);
        r->data = data;
        r->duration = (data && [data length] > 0) ? dw_ap_wav_duration((const unsigned char *)[data bytes], [data length]) : 0.0;
        if (outError) *outError = nil;
    }
    return self;
}
- (instancetype)initWithData:(NSData *)data fileTypeHint:(NSString *)uti error:(NSError **)outError {
    return [self initWithData:data error:outError];
}
- (BOOL)prepareToPlay { aprec(self)->prepared = 1; return YES; }
- (BOOL)play {
    APRec *r = aprec(self);
    if (r->finished && r->duration > 0 && r->currentTime >= r->duration - 1e-6) r->currentTime = 0;
    r->playing = 1; r->finished = 0;
    return YES;
}
- (BOOL)playAtTime:(double)time { (void)time; return [self play]; }
- (void)pause { aprec(self)->playing = 0; }
- (void)stop {
    APRec *r = aprec(self);
    r->playing = 0; r->currentTime = 0;
}
- (BOOL)isPlaying { return aprec(self)->playing ? YES : NO; }
- (NSUInteger)numberOfChannels { return 1; }
- (double)duration { return aprec(self)->duration; }
- (double)currentTime { return aprec(self)->currentTime; }
- (void)setCurrentTime:(double)t { APRec *r = aprec(self); r->currentTime = t < 0 ? 0 : t; r->finished = 0; }
- (float)volume { return (float)aprec(self)->volume; }
- (void)setVolume:(float)v { aprec(self)->volume = v; }
- (float)rate { return (float)aprec(self)->rate; }
- (void)setRate:(float)v { aprec(self)->rate = v; }
- (float)pan { return (float)aprec(self)->pan; }
- (void)setPan:(float)v { aprec(self)->pan = v; }
- (BOOL)enableRate { return aprec(self)->enableRate ? YES : NO; }
- (void)setEnableRate:(BOOL)b { aprec(self)->enableRate = b ? 1 : 0; }
- (NSInteger)numberOfLoops { return aprec(self)->numberOfLoops; }
- (void)setNumberOfLoops:(NSInteger)n { aprec(self)->numberOfLoops = n; }
- (double)deviceCurrentTime { return (double)aprec(self)->deviceCurrentTime; }
- (NSURL *)url { return aprec(self)->url; }
- (NSData *)data { return aprec(self)->data; }
- (id)delegate { return aprec(self)->delegate; }
- (void)setDelegate:(id)d { aprec(self)->delegate = d; }
- (BOOL)isMeteringEnabled { return aprec(self)->metering ? YES : NO; }
- (void)setMeteringEnabled:(BOOL)b { aprec(self)->metering = b ? 1 : 0; }
- (void)updateMeters { aprec(self)->deviceCurrentTime += 0.0f; }
- (float)peakPowerForChannel:(NSUInteger)ch { (void)ch; return -160.0f; }
- (float)averagePowerForChannel:(NSUInteger)ch { (void)ch; return -160.0f; }
- (void)setVolume:(float)volume fadeDuration:(double)duration { (void)duration; aprec(self)->volume = volume; }

// Non-Apple: advance the simulated playback clock.
- (void)_dwAdvanceBy:(double)seconds {
    APRec *r = aprec(self);
    if (!r->playing) return;
    double t = r->currentTime + seconds * (r->rate > 0 ? r->rate : 1.0);
    double dur = r->duration;
    int finished = 0;
    if (dur > 0 && t >= dur) {
        if (r->numberOfLoops < 0) { t = 0; }                     // infinite
        else if (r->numberOfLoops > 0) { r->numberOfLoops -= 1; t = 0; }  // count loops
        else { t = dur; finished = 1; }
    }
    r->currentTime = t;
    if (finished) {
        r->playing = 0;
        if (!r->finished) {
            r->finished = 1;
            id del = r->delegate;
            if (del) {
                SEL sel = sel_registerName("audioPlayerDidFinishPlaying:successfully:");
                if (class_respondsToSelector(object_getClass(del), sel)) {
                    ((void (*)(id, SEL, id, BOOL))objc_msgSend)(del, sel, self, YES);
                }
            }
        }
    }
}
@end

// AVAudioPlayerDelegate has no required methods; a base implementation keeps
// the protocol usable from Swift/ObjC subclasses.
@implementation AVAudioPlayerDelegateShim
@end
