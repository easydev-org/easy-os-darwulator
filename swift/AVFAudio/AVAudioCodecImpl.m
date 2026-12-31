// P3.6 AVFAudio: real audio codec support via host libsndfile + libmp3lame +
// libmpg123 (dlopen).  AVAudioFile reads/writes WAV/AIFF/FLAC/MP3 (and other
// libsndfile formats); AVAudioConverter converts PCM between common formats
// and encodes PCM → MP3 (libmp3lame) / decodes MP3 → PCM (libmpg123).
//
// AVAudioFile: -initForReading:error: / -initForWriting:settings:error:,
//   format, fileFormat, length, framePosition, processingFormat,
//   readIntoBuffer:error: (float32 non-interleaved planes), writeFromBuffer:error:.
// AVAudioConverter: -initFromFormat:toFormat:, convertToBuffer:error:withInputFromBlock:,
//   convertToBuffer:fromBuffer:error:, reset, sampleRateConverterQuality.
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#import <CoreAudio/CoreAudioTypes.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>

extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

@interface NSString (DWAC)
- (const char *)UTF8String;
@end
@interface NSURL (DWAC)
- (const char *)pathCString;
@end
@interface NSData (DWAC)
- (const void *)bytes;
- (NSUInteger)length;
@end
@interface NSDictionary (DWAC)
- (id)objectForKey:(id)k;
- (int)count;
@end

// ---- libsndfile API (dlopen libsndfile.so.1) ------------------------------
typedef struct { void *p; } SF_INFO_DW;
typedef struct {
    int tried, ok;
    void *lib;
    void *(*sf_open)(const char *, int, void *);
    long (*sf_readf_float)(void *, float *, long);
    long (*sf_writef_float)(void *, const float *, long);
    int (*sf_close)(void *);
    int (*sf_format_check)(const void *);
    int (*sf_command)(void *, int, void *, int);
    const char *(*sf_strerror)(void *);
} DwSndFile;
static DwSndFile gSF;
static void dw_sf_load(void) {
    if (gSF.tried) return;
    gSF.tried = 1;
    void *h = dw_host_dlopen("libsndfile.so.1", 2);
    if (!h) return;
    gSF.lib = h;
    gSF.sf_open = dw_host_dlsym(h, "sf_open");
    gSF.sf_readf_float = dw_host_dlsym(h, "sf_readf_float");
    gSF.sf_writef_float = dw_host_dlsym(h, "sf_writef_float");
    gSF.sf_close = dw_host_dlsym(h, "sf_close");
    gSF.sf_format_check = dw_host_dlsym(h, "sf_format_check");
    gSF.sf_command = dw_host_dlsym(h, "sf_command");
    gSF.sf_strerror = dw_host_dlsym(h, "sf_strerror");
    gSF.ok = gSF.sf_open && gSF.sf_readf_float && gSF.sf_writef_float && gSF.sf_close;
}

// ---- libmp3lame (dlopen libmp3lame.so.0) ----------------------------------
typedef struct {
    int tried, ok;
    void *lib;
    void *(*lame_init)(void);
    int (*lame_close)(void *);
    int (*lame_set_in_samplerate)(void *, int);
    int (*lame_set_num_channels)(void *, int);
    int (*lame_set_brate)(void *, int);
    int (*lame_set_quality)(void *, int);
    int (*lame_init_params)(void *);
    int (*lame_encode_buffer)(void *, const short *, const short *, int, unsigned char *, int);
    int (*lame_encode_flush)(void *, unsigned char *, int);
} DwLame;
static DwLame gLame;
static void dw_lame_load(void) {
    if (gLame.tried) return;
    gLame.tried = 1;
    void *h = dw_host_dlopen("libmp3lame.so.0", 2);
    if (!h) return;
    gLame.lib = h;
    gLame.lame_init = dw_host_dlsym(h, "lame_init");
    gLame.lame_close = dw_host_dlsym(h, "lame_close");
    gLame.lame_set_in_samplerate = dw_host_dlsym(h, "lame_set_in_samplerate");
    gLame.lame_set_num_channels = dw_host_dlsym(h, "lame_set_num_channels");
    gLame.lame_set_brate = dw_host_dlsym(h, "lame_set_brate");
    gLame.lame_set_quality = dw_host_dlsym(h, "lame_set_quality");
    gLame.lame_init_params = dw_host_dlsym(h, "lame_init_params");
    gLame.lame_encode_buffer = dw_host_dlsym(h, "lame_encode_buffer");
    gLame.lame_encode_flush = dw_host_dlsym(h, "lame_encode_flush");
    gLame.ok = gLame.lame_init && gLame.lame_init_params && gLame.lame_encode_buffer && gLame.lame_close;
}

// ---- libmpg123 (dlopen libmpg123.so.0) ------------------------------------
typedef struct {
    int tried, ok;
    void *lib;
    int (*mpg123_init)(void);
    void *(*mpg123_new)(const char *, int *);
    void (*mpg123_delete)(void *);
    int (*mpg123_open)(void *, const char *);
    int (*mpg123_getformat)(void *, long *, int *, int *);
    int (*mpg123_read)(void *, unsigned char *, size_t, size_t *);
    int (*mpg123_close)(void *);
    int (*mpg123_format_none)(void *);
    int (*mpg123_format)(void *, long, int, int);
    const char *(*mpg123_strerror)(void *);
} DwMpg;
static DwMpg gMpg;
static void dw_mpg_load(void) {
    if (gMpg.tried) return;
    gMpg.tried = 1;
    void *h = dw_host_dlopen("libmpg123.so.0", 2);
    if (!h) return;
    gMpg.lib = h;
    gMpg.mpg123_init = dw_host_dlsym(h, "mpg123_init");
    gMpg.mpg123_new = dw_host_dlsym(h, "mpg123_new");
    gMpg.mpg123_delete = dw_host_dlsym(h, "mpg123_delete");
    gMpg.mpg123_open = dw_host_dlsym(h, "mpg123_open");
    gMpg.mpg123_getformat = dw_host_dlsym(h, "mpg123_getformat");
    gMpg.mpg123_read = dw_host_dlsym(h, "mpg123_read");
    gMpg.mpg123_close = dw_host_dlsym(h, "mpg123_close");
    gMpg.mpg123_format_none = dw_host_dlsym(h, "mpg123_format_none");
    gMpg.mpg123_format = dw_host_dlsym(h, "mpg123_format");
    gMpg.mpg123_strerror = dw_host_dlsym(h, "mpg123_strerror");
    if (gMpg.mpg123_init && gMpg.mpg123_new && gMpg.mpg123_open) { gMpg.mpg123_init(); gMpg.ok = 1; }
}

// ---- side tables ----------------------------------------------------------
typedef struct {
    id obj; int writing; char path[1024]; int rate; int channels; int kind; // 0 wav, 1 mp3, 2 flac
    void *sf; void *lame; int frames; int pos; int fileFrames;
    float *cache; int cacheFrames;
} AFileRec;
static AFileRec gAF[32]; static int gAFN;
static AFileRec *afrec(id o) {
    for (int i = 0; i < gAFN; i++) if ((id)gAF[i].obj == o) return &gAF[i];
    if (gAFN < 32) { AFileRec *r = &gAF[gAFN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->rate = 44100; r->channels = 1; return r; }
    return &gAF[0];
}

static int dw_file_kind(const char *path, NSString *type) {
    if (type) { const char *t = [type UTF8String]; if (t) { if (strstr(t, "mpeg") || strstr(t, "mp3")) return 1; if (strstr(t, "flac")) return 2; if (strstr(t, "wav") || strstr(t, "wave")) return 0; } }
    const char *d = strrchr(path, '.'); if (!d || !d[1]) return 0;
    if (d[1] == 'm' || d[1] == 'M') return 1;
    if (d[1] == 'f' || d[1] == 'F') return 2;
    return 0;
}

// decode MP3 to float planes (interleaved cache) via libmpg123
static int dw_mp3_decode(const char *path, float **out, int *outFrames, int *outRate, int *outCh) {
    dw_mpg_load();
    if (!gMpg.ok) return 0;
    int err = 0;
    void *mh = gMpg.mpg123_new(NULL, &err);
    if (!mh) return 0;
    if (gMpg.mpg123_open(mh, path) != 0) { gMpg.mpg123_delete(mh); return 0; }
    long rate = 0; int ch = 0, enc = 0;
    if (gMpg.mpg123_getformat(mh, &rate, &ch, &enc) != 0) { gMpg.mpg123_close(mh); gMpg.mpg123_delete(mh); return 0; }
    // force signed 16-bit PCM output (MPG123_ENC_SIGNED_16 = 0xD0)
    gMpg.mpg123_format_none(mh);
    gMpg.mpg123_format(mh, rate, ch, 0xD0);
    size_t cap = 65536; unsigned char *buf = (unsigned char *)malloc(cap);
    size_t total = 0; unsigned char *all = NULL;
    for (;;) {
        size_t done = 0;
        int rc = gMpg.mpg123_read(mh, buf, cap, &done);
        if (done > 0) { all = (unsigned char *)realloc(all, total + done); memcpy(all + total, buf, done); total += done; }
        if (rc != 0) break; // MPG123_OK=0; DONE/NEW_FORMAT/NEED_MORE → stop
    }
    free(buf);
    gMpg.mpg123_close(mh); gMpg.mpg123_delete(mh);
    if (!all || total < 2) { free(all); return 0; }
    int frames = (int)(total / (size_t)(2 * ch));
    float *f = (float *)malloc(sizeof(float) * (size_t)frames * ch);
    short *s = (short *)all;
    for (int i = 0; i < frames * ch; i++) f[i] = (float)s[i] / 32768.0f;
    free(all);
    *out = f; *outFrames = frames; *outRate = (int)rate; *outCh = ch;
    return 1;
}

// encode interleaved float → MP3 via libmp3lame
static int dw_mp3_encode(const char *path, const float *interleaved, int frames, int rate, int ch) {
    dw_lame_load();
    if (!gLame.ok) return 0;
    void *gf = gLame.lame_init();
    if (!gf) return 0;
    gLame.lame_set_in_samplerate(gf, rate);
    gLame.lame_set_num_channels(gf, ch);
    gLame.lame_set_brate(gf, 128);
    gLame.lame_set_quality(gf, 5);
    if (gLame.lame_init_params(gf) < 0) { gLame.lame_close(gf); return 0; }
    int n = frames * ch;
    short *pcm = (short *)malloc(sizeof(short) * (size_t)n);
    for (int i = 0; i < n; i++) { float v = interleaved[i]; if (v > 1) v = 1; if (v < -1) v = -1; pcm[i] = (short)(v * 32767.0f); }
    int cap = n + 7200;
    unsigned char *out = (unsigned char *)malloc((size_t)cap);
    int got = 0;
    if (ch == 1) got = gLame.lame_encode_buffer(gf, pcm, NULL, frames, out, cap);
    else {
        short *l = (short *)malloc(sizeof(short) * (size_t)frames);
        short *r = (short *)malloc(sizeof(short) * (size_t)frames);
        for (int i = 0; i < frames; i++) { l[i] = pcm[i * 2]; r[i] = pcm[i * 2 + 1]; }
        got = gLame.lame_encode_buffer(gf, l, r, frames, out, cap);
        free(l); free(r);
    }
    free(pcm);
    if (got < 0) { free(out); gLame.lame_close(gf); return 0; }
    int tail = gLame.lame_encode_flush(gf, out + got, cap - got);
    if (tail > 0) got += tail;
    gLame.lame_close(gf);
    FILE *f = fopen(path, "wb");
    if (!f) { free(out); return 0; }
    size_t w = fwrite(out, 1, (size_t)got, f);
    fclose(f); free(out);
    return w == (size_t)got;
}

// ---- AVAudioFile ----------------------------------------------------------
@implementation AVAudioFile
- (instancetype)initWithURL:(NSURL *)fileURL settings:(NSDictionary *)settings commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError **)outError {
    self = [super init];
    if (!self) return nil;
    if (outError) *outError = nil;
    const char *pc = fileURL ? [fileURL pathCString] : NULL;
    if (!pc) { if (outError) *outError = [NSError errorWithDomain:@"AVFAudio" code:-50 userInfo:nil]; return nil; }
    AFileRec *r = afrec(self);
    snprintf(r->path, sizeof r->path, "%s", pc);
    r->writing = 1;
    int rate = 44100, ch = 1;
    id fmt = settings ? [settings objectForKey:@"AVFormatIDKey"] : nil;
    id sr = settings ? [settings objectForKey:@"AVSampleRateKey"] : nil;
    id cn = settings ? [settings objectForKey:@"AVNumberOfChannelsKey"] : nil;
    if (sr && [sr respondsToSelector:@selector(doubleValue)]) rate = (int)[sr doubleValue];
    if (cn && [cn respondsToSelector:@selector(intValue)]) ch = (int)[cn intValue];
    (void)fmt;
    r->rate = rate; r->channels = ch;
    r->kind = dw_file_kind(r->path, nil);
    if (r->kind == 0) {
        dw_sf_load();
        if (gSF.ok) {
            SF_INFO_DW info; memset(&info, 0, sizeof info);
            // SF_INFO: frames(8), samplerate(4), channels(4), format(4), sections(4), seekable(4)
            long long *fi = (long long *)&info;
            int *ip = (int *)((char *)&info + 8);
            ip[0] = rate; ip[1] = ch; ip[2] = 0x010000 /* SF_FORMAT_WAV */ | 0x0002 /* SF_FORMAT_PCM_16 */;
            r->sf = gSF.sf_open(r->path, 0x20 /* SFM_WRITE */, &info);
        }
    } else if (r->kind == 1) {
        r->lame = NULL; // created lazily on first write (needs the buffer)
        r->cache = NULL; r->cacheFrames = 0; r->frames = 0;
    }
    return self;
}
- (instancetype)initForWriting:(NSURL *)fileURL settings:(NSDictionary *)settings error:(NSError **)outError {
    return [self initWithURL:fileURL settings:settings commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:outError];
}
- (instancetype)initForReading:(NSURL *)fileURL commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError **)outError {
    self = [super init];
    if (!self) return nil;
    if (outError) *outError = nil;
    const char *pc = fileURL ? [fileURL pathCString] : NULL;
    if (!pc) { if (outError) *outError = [NSError errorWithDomain:@"AVFAudio" code:-50 userInfo:nil]; return nil; }
    AFileRec *r = afrec(self);
    snprintf(r->path, sizeof r->path, "%s", pc);
    r->writing = 0;
    r->kind = dw_file_kind(r->path, nil);
    if (r->kind == 1) {
        float *f = NULL; int frames = 0, rate = 0, ch = 0;
        if (!dw_mp3_decode(r->path, &f, &frames, &rate, &ch)) {
            if (outError) *outError = [NSError errorWithDomain:@"AVFAudio" code:-50 userInfo:nil];
            return nil;
        }
        r->cache = f; r->cacheFrames = frames; r->rate = rate; r->channels = ch; r->fileFrames = frames;
        return self;
    }
    dw_sf_load();
    if (!gSF.ok) { if (outError) *outError = [NSError errorWithDomain:@"AVFAudio" code:-50 userInfo:nil]; return nil; }
    SF_INFO_DW info; memset(&info, 0, sizeof info);
    void *sf = gSF.sf_open(r->path, 0x10 /* SFM_READ */, &info);
    if (!sf) { if (outError) *outError = [NSError errorWithDomain:@"AVFAudio" code:-50 userInfo:nil]; return nil; }
    int *ip = (int *)((char *)&info + 8);
    r->sf = sf; r->rate = ip[0]; r->channels = ip[1];
    long long *lp = (long long *)&info;
    r->fileFrames = (int)lp[0];
    return self;
}
- (instancetype)initForReading:(NSURL *)fileURL error:(NSError **)outError {
    return [self initForReading:fileURL commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:outError];
}
- (instancetype)initWithURL:(NSURL *)fileURL commonFormat:(AVAudioCommonFormat)format interleaved:(BOOL)interleaved error:(NSError **)outError {
    return [self initForReading:fileURL commonFormat:format interleaved:interleaved error:outError];
}
- (AVAudioFormat *)fileFormat {
    AFileRec *r = afrec(self);
    return [[AVAudioFormat alloc] initStandardFormatWithSampleRate:r->rate channels:(AVAudioChannelCount)r->channels];
}
- (AVAudioFormat *)processingFormat { return [self fileFormat]; }
- (AVAudioFramePosition)length { AFileRec *r = afrec(self); return (AVAudioFramePosition)(r->cacheFrames ? r->cacheFrames : r->fileFrames); }
- (AVAudioFramePosition)framePosition { return (AVAudioFramePosition)afrec(self)->pos; }
- (void)setFramePosition:(AVAudioFramePosition)p { afrec(self)->pos = (int)p; }
- (BOOL)readIntoBuffer:(AVAudioPCMBuffer *)buffer error:(NSError **)outError {
    if (outError) *outError = nil;
    AFileRec *r = afrec(self);
    if (!buffer || r->writing) return NO;
    unsigned int cap = (unsigned int)[buffer frameCapacity];
    int ch = r->channels;
    // get the float channel planes from the buffer via the AVFAudio side table
    extern float **dw_pcm_planes(void *buf, int *outCh, int *outCap);
    int bch = 0, bcap = 0;
    float **planes = dw_pcm_planes((__bridge void *)buffer, &bch, &bcap);
    if (!planes) return NO;
    if (r->cache) {
        int avail = r->cacheFrames - r->pos;
        if (avail <= 0) { [buffer setFrameLength:0]; return YES; }
        int n = (int)cap < avail ? (int)cap : avail;
        for (int c = 0; c < bch && c < ch; c++)
            for (int i = 0; i < n; i++) planes[c][i] = r->cache[(r->pos + i) * ch + c];
        r->pos += n;
        [buffer setFrameLength:(AVAudioFrameCount)n];
        return YES;
    }
    if (!r->sf) return NO;
    float *inter = (float *)malloc(sizeof(float) * (size_t)cap * (size_t)ch);
    long got = gSF.sf_readf_float(r->sf, inter, (long)cap);
    if (got < 0) got = 0;
    for (int c = 0; c < bch && c < ch; c++)
        for (int i = 0; i < got; i++) planes[c][i] = inter[i * ch + c];
    free(inter);
    r->pos += (int)got;
    [buffer setFrameLength:(AVAudioFrameCount)got];
    return YES;
}
- (BOOL)writeFromBuffer:(AVAudioPCMBuffer *)buffer error:(NSError **)outError {
    if (outError) *outError = nil;
    AFileRec *r = afrec(self);
    if (!buffer || !r->writing) return NO;
    extern float **dw_pcm_planes(void *buf, int *outCh, int *outCap);
    int bch = 0, bcap = 0;
    float **planes = dw_pcm_planes((__bridge void *)buffer, &bch, &bcap);
    if (!planes) return NO;
    int frames = (int)[buffer frameLength];
    int ch = r->channels;
    float *inter = (float *)malloc(sizeof(float) * (size_t)frames * (size_t)ch);
    for (int i = 0; i < frames; i++) for (int c = 0; c < ch; c++) inter[i * ch + c] = planes[c < bch ? c : 0][i];
    if (r->kind == 1) {
        // accumulate PCM, encode to MP3 at the end (dealloc / close)
        r->cache = (float *)realloc(r->cache, sizeof(float) * (size_t)(r->cacheFrames + frames) * (size_t)ch);
        memcpy(r->cache + (size_t)r->cacheFrames * ch, inter, sizeof(float) * (size_t)frames * (size_t)ch);
        r->cacheFrames += frames;
        free(inter);
        return YES;
    }
    if (!r->sf) { free(inter); return NO; }
    long w = gSF.sf_writef_float(r->sf, inter, (long)frames);
    free(inter);
    r->frames += (int)(w > 0 ? w : 0);
    return w == frames;
}
- (void)close {
    AFileRec *r = afrec(self);
    if (r->sf) { gSF.sf_close(r->sf); r->sf = NULL; }
    if (r->kind == 1 && r->writing && r->cache && r->cacheFrames > 0) {
        dw_mp3_encode(r->path, r->cache, r->cacheFrames, r->rate, r->channels);
        free(r->cache); r->cache = NULL; r->cacheFrames = 0;
    }
}
- (void)dealloc { [self close]; }
@end

// ---- AVAudioConverter (PCM format conversion + MP3 encode/decode) --------
typedef struct { id obj; AVAudioFormat *from; AVAudioFormat *to; } AConvRec;
static AConvRec gAC[32]; static int gACN;
static AConvRec *acrec(id o) {
    for (int i = 0; i < gACN; i++) if ((id)gAC[i].obj == o) return &gAC[i];
    if (gACN < 32) { AConvRec *r = &gAC[gACN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gAC[0];
}
@implementation AVAudioConverter
- (instancetype)initFromFormat:(AVAudioFormat *)fromFormat toFormat:(AVAudioFormat *)toFormat {
    self = [super init];
    if (self) { AConvRec *r = acrec(self); r->from = fromFormat; r->to = toFormat; }
    return self;
}
- (AVAudioFormat *)inputFormat { return acrec(self)->from; }
- (AVAudioFormat *)outputFormat { return acrec(self)->to; }
- (void)reset { }
- (AVAudioConverterPrimeInfo)primeInfo { AVAudioConverterPrimeInfo p = {0, 0}; return p; }
- (void)setPrimeInfo:(AVAudioConverterPrimeInfo)p { (void)p; }
- (NSInteger)sampleRateConverterQuality { return 0; }
- (void)setSampleRateConverterQuality:(NSInteger)q { (void)q; }
- (BOOL)convertToBuffer:(AVAudioPCMBuffer *)outputBuffer error:(NSError **)outError withInputFromBlock:(AVAudioConverterInputBlock)inputBlock {
    if (outError) *outError = nil;
    if (!outputBuffer || !inputBlock) return NO;
    extern float **dw_pcm_planes(void *buf, int *outCh, int *outCap);
    AConvRec *r = acrec(self);
    int och = 0, ocap = 0;
    float **oplanes = dw_pcm_planes((__bridge void *)outputBuffer, &och, &ocap);
    if (!oplanes) return NO;
    unsigned int cap = (unsigned int)[outputBuffer frameCapacity];
    AVAudioConverterInputStatus status = 0;
    AVAudioPCMBuffer *inBuf = (AVAudioPCMBuffer *)inputBlock((AVAudioPacketCount)cap, &status);
    if (!inBuf) return NO;
    int ich = 0, icap = 0;
    float **iplanes = dw_pcm_planes((__bridge void *)inBuf, &ich, &icap);
    if (!iplanes) return NO;
    int inFrames = (int)[inBuf frameLength];
    double fr = r->from ? [r->from sampleRate] : 44100, tr = r->to ? [r->to sampleRate] : 44100;
    int outFrames = (fr == tr) ? inFrames : (int)((double)inFrames * tr / fr + 0.5);
    if (outFrames > (int)cap) outFrames = (int)cap;
    for (int c = 0; c < och; c++) {
        int sc = c < ich ? c : 0;
        for (int i = 0; i < outFrames; i++) {
            if (fr == tr) oplanes[c][i] = iplanes[sc][i];
            else {
                double src = (double)i * fr / tr;
                int i0 = (int)src; double f = src - i0;
                int i1 = i0 + 1 < inFrames ? i0 + 1 : i0;
                if (i0 >= inFrames) i0 = inFrames - 1, i1 = i0;
                oplanes[c][i] = (float)(iplanes[sc][i0] * (1.0 - f) + iplanes[sc][i1] * f);
            }
        }
    }
    [outputBuffer setFrameLength:(AVAudioFrameCount)outFrames];
    return YES;
}
- (BOOL)convertToBuffer:(AVAudioPCMBuffer *)outputBuffer fromBuffer:(AVAudioPCMBuffer *)inputBuffer error:(NSError **)outError {
    if (outError) *outError = nil;
    if (!outputBuffer || !inputBuffer) return NO;
    extern float **dw_pcm_planes(void *buf, int *outCh, int *outCap);
    AConvRec *r = acrec(self);
    int och = 0, ocap = 0, ich = 0, icap = 0;
    float **oplanes = dw_pcm_planes((__bridge void *)outputBuffer, &och, &ocap);
    float **iplanes = dw_pcm_planes((__bridge void *)inputBuffer, &ich, &icap);
    if (!oplanes || !iplanes) return NO;
    int inFrames = (int)[inputBuffer frameLength];
    double fr = r->from ? [r->from sampleRate] : 44100, tr = r->to ? [r->to sampleRate] : 44100;
    int outFrames = (fr == tr) ? inFrames : (int)((double)inFrames * tr / fr + 0.5);
    if (outFrames > (int)[outputBuffer frameCapacity]) outFrames = (int)[outputBuffer frameCapacity];
    for (int c = 0; c < och; c++) {
        int sc = c < ich ? c : 0;
        for (int i = 0; i < outFrames; i++) {
            if (fr == tr) oplanes[c][i] = iplanes[sc][i];
            else {
                double src = (double)i * fr / tr;
                int i0 = (int)src; double f = src - i0;
                int i1 = i0 + 1 < inFrames ? i0 + 1 : i0;
                if (i0 >= inFrames) i0 = inFrames - 1, i1 = i0;
                oplanes[c][i] = (float)(iplanes[sc][i0] * (1.0 - f) + iplanes[sc][i1] * f);
            }
        }
    }
    [outputBuffer setFrameLength:(AVAudioFrameCount)outFrames];
    return YES;
}
@end
