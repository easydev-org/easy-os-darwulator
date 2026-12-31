// P3.6 AVFAudio: AVAudioFormat / AVAudioPCMBuffer / AVAudioTime / AVAudioNode
// / AVAudioPlayerNode / AVAudioMixerNode / AVAudioOutputNode / AVAudioInputNode
// / AVAudioEngine with offline manual rendering.
//
// AVAudioEngine keeps an attached-node set and connections; AVAudioPlayerNode
// queues scheduled PCM buffers; enableManualRenderingMode:format:… +
// renderOffline:toBuffer:error: copies/mixes the queued float32 samples into
// the caller's buffer (and advances manualRenderingSampleTime).
#import <Foundation/Foundation.h>
#import <AVFAudio/AVFAudio.h>
#import <CoreAudio/CoreAudioTypes.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdlib.h>
#include <string.h>

@interface NSString (DWAE)
- (const char *)UTF8String;
@end

// ---- side tables ----------------------------------------------------------
typedef struct {
    id obj;
    double sampleRate;
    unsigned int channels;
    int commonFormat;      // AVAudioCommonFormat
    int interleaved;
    AudioStreamBasicDescription asbd;
    AudioBufferList *abl;
    float *channelData[8];
    int16_t *channelData16[8];
} FormatRec;
static FormatRec gFmt[64]; static int gFmtN;
static FormatRec *fmtRec(id o) {
    for (int i = 0; i < gFmtN; i++) if ((id)gFmt[i].obj == o) return &gFmt[i];
    if (gFmtN < 64) { FormatRec *r = &gFmt[gFmtN++]; memset(r, 0, sizeof(*r)); r->obj = o; r->sampleRate = 44100; r->channels = 2; r->commonFormat = AVAudioPCMFormatFloat32; return r; }
    return &gFmt[0];
}

typedef struct {
    id obj;
    AVAudioFormat *format;
    unsigned int frameCapacity;
    unsigned int frameLength;
    float *data[8];        // float32 channel planes (capacity frames)
    AudioBufferList *abl;
    int16_t *data16[8];
} BufRec;
static BufRec gBuf[128]; static int gBufN;
static BufRec *bufRec(id o) {
    for (int i = 0; i < gBufN; i++) if ((id)gBuf[i].obj == o) return &gBuf[i];
    if (gBufN < 128) { BufRec *r = &gBuf[gBufN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gBuf[0];
}

typedef struct { id obj; uint64_t hostTime; int64_t sampleTime; double sampleRate; int hostValid, sampleValid; } TimeRec;
static TimeRec gTime[64]; static int gTimeN;
static TimeRec *timeRec(id o) {
    for (int i = 0; i < gTimeN; i++) if ((id)gTime[i].obj == o) return &gTime[i];
    if (gTimeN < 64) { TimeRec *r = &gTime[gTimeN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gTime[0];
}

#define AE_QUEUE_MAX 8
typedef struct { id obj; AVAudioEngine *engine; int isPlayer; int playing; int queueSlots[AE_QUEUE_MAX]; unsigned int queueCount; unsigned int playedFrames; } NodeRec;
static NodeRec gNode[64]; static int gNodeN;
static NodeRec *nodeRec(id o) {
    for (int i = 0; i < gNodeN; i++) if ((id)gNode[i].obj == o) return &gNode[i];
    if (gNodeN < 64) { NodeRec *r = &gNode[gNodeN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gNode[0];
}

typedef struct {
    id obj;
    int running, prepared, manualMode, manualFormatChannels;
    double manualFormatRate;
    unsigned int maxFrames;
    int64_t manualSampleTime;
    int nodeSlots[32]; unsigned int nodeCount;
    NSMutableArray *connections; // pairs (from, to)
    AVAudioMixerNode *mixer;
    AVAudioOutputNode *output;
    AVAudioInputNode *input;
} EngineRec;
static EngineRec gEng[16]; static int gEngN;
static EngineRec *engRec(id o) {
    for (int i = 0; i < gEngN; i++) if ((id)gEng[i].obj == o) return &gEng[i];
    if (gEngN < 16) { EngineRec *r = &gEng[gEngN++]; memset(r, 0, sizeof(*r)); r->obj = o; return r; }
    return &gEng[0];
}

// ---- AVAudioFormat --------------------------------------------------------
@implementation AVAudioFormat
- (instancetype)initStandardFormatWithSampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels {
    self = [super init];
    if (self) {
        FormatRec *r = fmtRec(self);
        r->sampleRate = sampleRate; r->channels = channels; r->commonFormat = AVAudioPCMFormatFloat32; r->interleaved = 0;
        memset(&r->asbd, 0, sizeof r->asbd);
        r->asbd.mSampleRate = sampleRate;
        r->asbd.mFormatID = 0x6C70636D; // lpcm
        r->asbd.mFormatFlags = 0x9;     // float | packed
        r->asbd.mChannelsPerFrame = channels;
        r->asbd.mBitsPerChannel = 32;
        r->asbd.mBytesPerFrame = 4;
        r->asbd.mFramesPerPacket = 1;
        r->asbd.mBytesPerPacket = 4 * channels;
    }
    return self;
}
- (instancetype)initWithCommonFormat:(AVAudioCommonFormat)format sampleRate:(double)sampleRate channels:(AVAudioChannelCount)channels interleaved:(BOOL)interleaved {
    self = [super init];
    if (self) {
        FormatRec *r = fmtRec(self);
        r->sampleRate = sampleRate; r->channels = channels; r->commonFormat = (int)format; r->interleaved = interleaved ? 1 : 0;
        memset(&r->asbd, 0, sizeof r->asbd);
        r->asbd.mSampleRate = sampleRate;
        r->asbd.mChannelsPerFrame = channels;
        r->asbd.mFramesPerPacket = 1;
        r->asbd.mBitsPerChannel = format == AVAudioPCMFormatFloat64 ? 64 : (format == AVAudioPCMFormatInt16 ? 16 : 32);
        r->asbd.mBytesPerFrame = r->asbd.mBitsPerChannel / 8;
        r->asbd.mBytesPerPacket = r->asbd.mBytesPerFrame * channels;
    }
    return self;
}
- (instancetype)initWithStreamDescription:(const AudioStreamBasicDescription *)asbd {
    self = [super init];
    if (self && asbd) {
        FormatRec *r = fmtRec(self);
        r->sampleRate = asbd->mSampleRate; r->channels = asbd->mChannelsPerFrame;
        r->commonFormat = AVAudioPCMFormatFloat32; r->interleaved = 0;
        r->asbd = *asbd;
    }
    return self;
}
- (AVAudioCommonFormat)commonFormat { return (AVAudioCommonFormat)fmtRec(self)->commonFormat; }
- (AVAudioChannelCount)channelCount { return fmtRec(self)->channels; }
- (double)sampleRate { return fmtRec(self)->sampleRate; }
- (BOOL)isInterleaved { return fmtRec(self)->interleaved ? YES : NO; }
- (BOOL)isStandard { return fmtRec(self)->commonFormat == AVAudioPCMFormatFloat32 && !fmtRec(self)->interleaved; }
- (AudioStreamBasicDescription)streamDescription { return fmtRec(self)->asbd; }
- (BOOL)isEqual:(id)other {
    if (!other) return NO;
    FormatRec *a = fmtRec(self), *b = fmtRec(other);
    return a->sampleRate == b->sampleRate && a->channels == b->channels && a->commonFormat == b->commonFormat && a->interleaved == b->interleaved;
}
@end

// ---- AVAudioBuffer / AVAudioPCMBuffer -------------------------------------
@implementation AVAudioBuffer
- (AVAudioFormat *)format { return bufRec(self)->format; }
- (const AudioBufferList *)audioBufferList { return bufRec(self)->abl; }
- (AudioBufferList *)mutableAudioBufferList { return bufRec(self)->abl; }
- (id)copyWithZone:(void *)zone { (void)zone; return self; }
- (id)mutableCopyWithZone:(void *)zone { (void)zone; return self; }
@end

// C accessor for the AVFAudioCodecImpl file: float channel planes + count.
float **dw_pcm_planes(void *buf, int *outCh, int *outCap) {
    if (!buf) return NULL;
    BufRec *b = bufRec((__bridge id)buf);
    if (outCh) *outCh = fmtRec(b->format)->channels > 0 ? (int)fmtRec(b->format)->channels : 1;
    if (outCap) *outCap = (int)b->frameCapacity;
    return b->data;
}

@implementation AVAudioPCMBuffer
- (instancetype)initWithPCMFormat:(AVAudioFormat *)format frameCapacity:(AVAudioFrameCount)frameCapacity {
    self = [super init];
    if (!self) return nil;
    BufRec *b = bufRec(self);
    b->format = format;
    b->frameCapacity = frameCapacity;
    b->frameLength = 0;
    FormatRec *f = fmtRec(format);
    unsigned int ch = f->channels > 0 ? f->channels : 2;
    if (ch > 8) ch = 8;
    for (unsigned int c = 0; c < ch; c++) {
        b->data[c] = (float *)calloc(frameCapacity > 0 ? frameCapacity : 1, sizeof(float));
        b->data16[c] = (int16_t *)calloc(frameCapacity > 0 ? frameCapacity : 1, sizeof(int16_t));
    }
    // AudioBufferList: 1 buffer per channel (non-interleaved)
    size_t ablSize = sizeof(AudioBufferList) + (ch > 1 ? (ch - 1) * sizeof(AudioBuffer) : 0);
    b->abl = (AudioBufferList *)calloc(1, ablSize);
    b->abl->mNumberBuffers = ch;
    for (unsigned int c = 0; c < ch; c++) {
        b->abl->mBuffers[c].mNumberChannels = 1;
        b->abl->mBuffers[c].mDataByteSize = frameCapacity * sizeof(float);
        b->abl->mBuffers[c].mData = b->data[c];
    }
    return self;
}
- (AVAudioFrameCount)frameCapacity { return bufRec(self)->frameCapacity; }
- (AVAudioFrameCount)frameLength { return bufRec(self)->frameLength; }
- (void)setFrameLength:(AVAudioFrameCount)n { BufRec *b = bufRec(self); if (n > b->frameCapacity) n = b->frameCapacity; b->frameLength = n; }
- (NSUInteger)stride { return 1; }
- (float *const *)floatChannelData { return bufRec(self)->data; }
- (int16_t *const *)int16ChannelData { return bufRec(self)->data16; }
- (int32_t *const *)int32ChannelData { return NULL; }
@end

// ---- AVAudioTime ----------------------------------------------------------
@implementation AVAudioTime
- (instancetype)initWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate {
    self = [super init];
    if (self) { TimeRec *t = timeRec(self); t->sampleTime = sampleTime; t->sampleRate = sampleRate; t->sampleValid = 1; }
    return self;
}
- (instancetype)initWithHostTime:(uint64_t)hostTime {
    self = [super init];
    if (self) { TimeRec *t = timeRec(self); t->hostTime = hostTime; t->hostValid = 1; }
    return self;
}
- (instancetype)initWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate {
    self = [super init];
    if (self) { TimeRec *t = timeRec(self); t->hostTime = hostTime; t->hostValid = 1; t->sampleTime = sampleTime; t->sampleRate = sampleRate; t->sampleValid = 1; }
    return self;
}
+ (instancetype)timeWithSampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { return [[self alloc] initWithSampleTime:sampleTime atRate:sampleRate]; }
+ (instancetype)timeWithHostTime:(uint64_t)hostTime { return [[self alloc] initWithHostTime:hostTime]; }
+ (instancetype)timeWithHostTime:(uint64_t)hostTime sampleTime:(AVAudioFramePosition)sampleTime atRate:(double)sampleRate { return [[self alloc] initWithHostTime:hostTime sampleTime:sampleTime atRate:sampleRate]; }
- (BOOL)isHostTimeValid { return timeRec(self)->hostValid ? YES : NO; }
- (BOOL)isSampleTimeValid { return timeRec(self)->sampleValid ? YES : NO; }
- (uint64_t)hostTime { return timeRec(self)->hostTime; }
- (AVAudioFramePosition)sampleTime { return timeRec(self)->sampleTime; }
- (double)sampleRate { return timeRec(self)->sampleRate; }
+ (uint64_t)hostTimeForSeconds:(NSTimeInterval)seconds { return (uint64_t)(seconds * 1e9); }
+ (NSTimeInterval)secondsForHostTime:(uint64_t)hostTime { return (NSTimeInterval)hostTime / 1e9; }
@end

// ---- AVAudioNode / Player / Mixer / IO ------------------------------------
@implementation AVAudioNode
- (instancetype)init { self = [super init]; if (self) nodeRec(self); return self; }
- (AVAudioEngine *)engine { return nodeRec(self)->engine; }
- (NSUInteger)numberOfInputs { return 1; }
- (NSUInteger)numberOfOutputs { return 1; }
- (AVAudioFormat *)inputFormatForBus:(AVAudioNodeBus)bus { (void)bus; return nil; }
- (AVAudioFormat *)outputFormatForBus:(AVAudioNodeBus)bus { (void)bus; return nil; }
- (NSString *)nameForInputBus:(AVAudioNodeBus)bus { (void)bus; return nil; }
- (NSString *)nameForOutputBus:(AVAudioNodeBus)bus { (void)bus; return nil; }
- (void)reset { }
- (AVAudioTime *)lastRenderTime { return nil; }
@end

@implementation AVAudioPlayerNode
- (instancetype)init { self = [super init]; if (self) { NodeRec *n = nodeRec(self); n->isPlayer = 1; n->queueCount = 0; } return self; }
- (BOOL)isPlaying { return nodeRec(self)->playing ? YES : NO; }
- (void)play { nodeRec(self)->playing = 1; }
- (void)playAtTime:(AVAudioTime *)when { (void)when; nodeRec(self)->playing = 1; }
- (void)pause { nodeRec(self)->playing = 0; }
- (void)stop { NodeRec *n = nodeRec(self); n->playing = 0; n->queueCount = 0; n->playedFrames = 0; }
- (void)prepareWithFrameCount:(AVAudioFrameCount)frameCount { (void)frameCount; }
- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer completionHandler:(AVAudioNodeCompletionHandler)completionHandler {
    [self scheduleBuffer:buffer atTime:nil options:0 completionHandler:completionHandler];
}
- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer atTime:(AVAudioTime *)when options:(AVAudioPlayerNodeBufferOptions)options completionHandler:(AVAudioNodeCompletionHandler)completionHandler {
    (void)when; (void)options;
    if (buffer) {
        NodeRec *n = nodeRec(self);
        if (n->queueCount < AE_QUEUE_MAX) {
            // record the buffer's side-table slot
            for (int i = 0; i < gBufN; i++) if ((id)gBuf[i].obj == buffer) { n->queueSlots[n->queueCount++] = i; break; }
        }
    }
    if (completionHandler) completionHandler();
}
- (void)scheduleBuffer:(AVAudioPCMBuffer *)buffer completionCallbackType:(AVAudioPlayerNodeCompletionCallbackType)callbackType completionHandler:(AVAudioPlayerNodeCompletionHandler)completionHandler {
    [self scheduleBuffer:buffer atTime:nil options:0 completionHandler:^{ if (completionHandler) completionHandler(callbackType); }];
}
- (AVAudioTime *)playerTimeForNodeTime:(AVAudioTime *)nodeTime { (void)nodeTime; return nil; }
- (AVAudioTime *)nodeTimeForPlayerTime:(AVAudioTime *)playerTime { (void)playerTime; return nil; }
@end

@implementation AVAudioMixerNode
- (instancetype)init { self = [super init]; if (self) nodeRec(self); return self; }
- (AVAudioNodeBus)nextAvailableInputBus { return 0; }
- (float)outputVolume { return 1.0f; }
- (void)setOutputVolume:(float)v { (void)v; }
@end
@implementation AVAudioIONode
@end
@implementation AVAudioOutputNode
- (instancetype)init { self = [super init]; if (self) nodeRec(self); return self; }
@end
@implementation AVAudioInputNode
- (instancetype)init { self = [super init]; if (self) nodeRec(self); return self; }
@end

// ---- AVAudioEngine --------------------------------------------------------
@implementation AVAudioEngine
- (instancetype)init {
    self = [super init];
    if (self) {
        EngineRec *e = engRec(self);
        e->nodeCount = 0;
        e->connections = [NSMutableArray array];
        // AVAudioInputNode/OutputNode declare -init NS_UNAVAILABLE in the SDK
        // header, so create them through objc_msgSend on the class.
        e->mixer = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("AVAudioMixerNode"), sel_registerName("alloc"));
        e->mixer = ((id (*)(id, SEL))objc_msgSend)((id)e->mixer, sel_registerName("init"));
        e->output = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("AVAudioOutputNode"), sel_registerName("alloc"));
        e->output = ((id (*)(id, SEL))objc_msgSend)((id)e->output, sel_registerName("init"));
        e->input = ((id (*)(id, SEL))objc_msgSend)((id)objc_getClass("AVAudioInputNode"), sel_registerName("alloc"));
        e->input = ((id (*)(id, SEL))objc_msgSend)((id)e->input, sel_registerName("init"));
        nodeRec(e->mixer)->engine = self;
        nodeRec(e->output)->engine = self;
        nodeRec(e->input)->engine = self;
    }
    return self;
}
- (AVAudioMixerNode *)mainMixerNode { return engRec(self)->mixer; }
- (AVAudioOutputNode *)outputNode { return engRec(self)->output; }
- (AVAudioInputNode *)inputNode { return engRec(self)->input; }
- (BOOL)isRunning { return engRec(self)->running ? YES : NO; }
- (NSSet<AVAudioNode *> *)attachedNodes { return [NSSet set]; }
- (void)attachNode:(AVAudioNode *)node {
    if (!node) return;
    EngineRec *e = engRec(self);
    nodeRec(node)->engine = self;
    int slot = -1;
    for (int i = 0; i < gNodeN; i++) if ((id)gNode[i].obj == node) { slot = i; break; }
    if (slot < 0) return;
    for (unsigned int i = 0; i < e->nodeCount; i++) if (e->nodeSlots[i] == slot) return;
    if (e->nodeCount < 32) e->nodeSlots[e->nodeCount++] = slot;
}
- (void)detachNode:(AVAudioNode *)node {
    if (!node) return;
    EngineRec *e = engRec(self);
    int slot = -1;
    for (int i = 0; i < gNodeN; i++) if ((id)gNode[i].obj == node) { slot = i; break; }
    for (unsigned int i = 0; i < e->nodeCount; i++) {
        if (e->nodeSlots[i] == slot) {
            for (unsigned int k = i; k + 1 < e->nodeCount; k++) e->nodeSlots[k] = e->nodeSlots[k + 1];
            e->nodeCount--;
            break;
        }
    }
    nodeRec(node)->engine = nil;
}
- (void)connect:(AVAudioNode *)node1 to:(AVAudioNode *)node2 fromBus:(AVAudioNodeBus)bus1 toBus:(AVAudioNodeBus)bus2 format:(AVAudioFormat *)format {
    (void)bus1; (void)bus2; (void)format;
    if (!node1 || !node2) return;
    [engRec(self)->connections addObject:@[node1, node2]];
}
- (void)connect:(AVAudioNode *)node1 to:(AVAudioNode *)node2 format:(AVAudioFormat *)format {
    [self connect:node1 to:node2 fromBus:0 toBus:0 format:format];
}
- (void)disconnectNodeInput:(AVAudioNode *)node bus:(AVAudioNodeBus)bus { (void)node; (void)bus; }
- (void)disconnectNodeInput:(AVAudioNode *)node { (void)node; }
- (void)disconnectNodeOutput:(AVAudioNode *)node bus:(AVAudioNodeBus)bus { (void)node; (void)bus; }
- (void)disconnectNodeOutput:(AVAudioNode *)node { (void)node; }
- (void)prepare { engRec(self)->prepared = 1; }
- (BOOL)startAndReturnError:(NSError **)outError {
    if (outError) *outError = nil;
    EngineRec *e = engRec(self);
    e->running = 1;
    return YES;
}
- (void)pause { engRec(self)->running = 0; }
- (void)stop { engRec(self)->running = 0; }
- (void)reset { EngineRec *e = engRec(self); e->manualSampleTime = 0; }
- (BOOL)isInManualRenderingMode { return engRec(self)->manualMode ? YES : NO; }
- (AVAudioEngineManualRenderingMode)manualRenderingMode { return AVAudioEngineManualRenderingModeOffline; }
- (AVAudioFormat *)manualRenderingFormat { return nil; }
- (AVAudioFrameCount)manualRenderingMaximumFrameCount { return engRec(self)->maxFrames; }
- (AVAudioFramePosition)manualRenderingSampleTime { return engRec(self)->manualSampleTime; }
- (BOOL)enableManualRenderingMode:(AVAudioEngineManualRenderingMode)mode format:(AVAudioFormat *)pcmFormat maximumFrameCount:(AVAudioFrameCount)maximumFrameCount error:(NSError **)outError {
    (void)mode;
    if (outError) *outError = nil;
    EngineRec *e = engRec(self);
    e->manualMode = 1;
    e->maxFrames = maximumFrameCount;
    if (pcmFormat) {
        FormatRec *f = fmtRec(pcmFormat);
        e->manualFormatChannels = (int)f->channels;
        e->manualFormatRate = f->sampleRate;
    }
    return YES;
}
- (void)disableManualRenderingMode { engRec(self)->manualMode = 0; }
- (AVAudioEngineManualRenderingStatus)renderOffline:(AVAudioFrameCount)numberOfFrames toBuffer:(AVAudioPCMBuffer *)buffer error:(NSError **)outError {
    if (outError) *outError = nil;
    EngineRec *e = engRec(self);
    if (!e->manualMode || !buffer) return AVAudioEngineManualRenderingStatusError;
    BufRec *b = bufRec(buffer);
    if (numberOfFrames > b->frameCapacity) return AVAudioEngineManualRenderingStatusError;
    FormatRec *bf = fmtRec(b->format);
    unsigned int ch = bf->channels > 0 ? bf->channels : 2;
    if (ch > 8) ch = 8;
    // zero the output
    for (unsigned int c = 0; c < ch; c++) if (b->data[c]) memset(b->data[c], 0, numberOfFrames * sizeof(float));
    // mix every attached player node's queued buffers (first queued buffer per node).
    // NOTE: index loops, not for-in — Foundation here has no NSFastEnumeration.
    // The attached-node list is a plain C array in EngineRec (no ObjC
    // messaging in the render path — NSMutableArray here crashes on
    // count/objectAtIndex in this runtime).
    for (unsigned int ni = 0; ni < e->nodeCount; ni++) {
        NodeRec *nr = &gNode[e->nodeSlots[ni]];
        if (!nr->isPlayer || !nr->playing || nr->queueCount == 0) continue;
        BufRec *sb = &gBuf[nr->queueSlots[0]];
        if (!sb->format || sb->frameCapacity == 0) continue;
        FormatRec *sf = fmtRec(sb->format);
        unsigned int sch = sf->channels > 0 ? sf->channels : 1;
        if (sch > 8) sch = 8;
        unsigned int frames = sb->frameLength;
        unsigned int off = nr->playedFrames;
        unsigned int avail = frames > off ? frames - off : 0;
        unsigned int ncopy = numberOfFrames < avail ? numberOfFrames : avail;
        for (unsigned int c = 0; c < ch; c++) {
            unsigned int sc = c < sch ? c : 0;
            if (!sb->data[sc] || !b->data[c]) continue;
            for (unsigned int i = 0; i < ncopy; i++) b->data[c][i] += sb->data[sc][off + i];
        }
        nr->playedFrames = off + ncopy;
        if (nr->playedFrames >= frames) {
            for (unsigned int k = 0; k + 1 < nr->queueCount; k++) nr->queueSlots[k] = nr->queueSlots[k + 1];
            if (nr->queueCount > 0) nr->queueCount--;
            nr->playedFrames = 0;
        }
    }
    b->frameLength = numberOfFrames;
    e->manualSampleTime += numberOfFrames;
    return AVAudioEngineManualRenderingStatusSuccess;
}
@end
