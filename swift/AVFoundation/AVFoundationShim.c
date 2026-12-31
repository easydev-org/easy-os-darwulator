#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
void *AVMakeRectWithAspectRatioInsideRect(double ar, double *rect) { return NULL; }
int AVCaptureDeviceRequestAccessForMediaType(void *mediaType, void *handler) { return 0; }
int AVCaptureDeviceAuthorizationStatusForMediaType(void *mediaType) { return 0; }
void *AVAudioSessionSharedInstance(void) { return calloc(1, 8); }
int AVAudioSessionSetCategory(void *s, void *cat, unsigned long opts, void **err) { return 0; }
int AVAudioSessionSetActive(void *s, int active, void **err) { return 0; }
void *AVMediaTypeVideo(void) { return (void*)"vide"; }
void *AVMediaTypeAudio(void) { return (void*)"soun"; }

/* ---- CoreMedia CMTime C helpers (AVFoundation clients link these from
 * CoreMedia; the runtime has no separate CoreMedia dylib, so provide them
 * from libAVFoundation like the rest of the AV shims). ---- */
typedef long long DWCMTimeValue;
typedef int DWCMTimeScale;
typedef unsigned int DWCMTimeFlags;
typedef long long DWCMTimeEpoch;
typedef struct { DWCMTimeValue value; DWCMTimeScale timescale; DWCMTimeFlags flags; DWCMTimeEpoch epoch; } DWCMTime;
DWCMTime CMTimeMake(DWCMTimeValue value, DWCMTimeScale timescale) {
    DWCMTime t; t.value = value; t.timescale = timescale; t.flags = 1; t.epoch = 0; return t;
}
DWCMTime CMTimeMakeWithSeconds(double seconds, DWCMTimeScale preferredTimescale) {
    DWCMTime t; t.timescale = preferredTimescale > 0 ? preferredTimescale : 1000;
    t.value = (DWCMTimeValue)(seconds * (double)t.timescale); t.flags = 1; t.epoch = 0; return t;
}
double CMTimeGetSeconds(DWCMTime t) {
    if (t.timescale == 0) return 0.0;
    return (double)t.value / (double)t.timescale;
}
int CMTimeCompare(DWCMTime a, DWCMTime b) {
    double x = CMTimeGetSeconds(a), y = CMTimeGetSeconds(b);
    return x < y ? -1 : (x > y ? 1 : 0);
}
int CMTimeIsValid(DWCMTime t) { return (t.flags & 1) != 0 ? 1 : 0; }

/* CMTimeRangeMake(start, duration) — used by AVAssetExportSession timeRange. */
typedef struct { DWCMTime start; DWCMTime duration; } DWCMTimeRange;
DWCMTimeRange CMTimeRangeMake(DWCMTime start, DWCMTime duration) {
    DWCMTimeRange r; r.start = start; r.duration = duration; return r;
}


/* ---- CoreMedia CMBlockBuffer / CMSampleBuffer helpers (P3.6 AVAssetReader) ----
 * Layouts (allocated in AVAssetReaderTrackOutput copyNextSampleBuffer):
 *   CMBlockBuffer:  { void *data; size_t len; }
 *   CMSampleBuffer: { CMBlockBufferRef bb; double pts; double dur; }
 */
size_t CMBlockBufferGetDataLength(void *bb) {
    if (!bb) return 0;
    return ((size_t *)bb)[1];
}
int CMBlockBufferGetDataPointer(void *bb, size_t offset, size_t *lengthAtOffset, size_t *totalLength, char **dataPointer) {
    if (!bb) return -1;
    size_t len = ((size_t *)bb)[1];
    char *p = (char *)((void **)bb)[0];
    if (offset > len) return -1;
    if (lengthAtOffset) *lengthAtOffset = len - offset;
    if (totalLength) *totalLength = len;
    if (dataPointer) *dataPointer = p + offset;
    return 0;
}
void *CMSampleBufferGetDataBuffer(void *sb) {
    if (!sb) return NULL;
    return ((void **)sb)[0];
}
/* P3.6: video sample buffers carry a CVPixelBuffer in slot 3 (see
 * AVAssetReaderTrackOutput's IVF path); audio ones have slot 0 = block buffer. */
void *CMSampleBufferGetImageBuffer(void *sb) {
    if (!sb) return NULL;
    if (((void **)sb)[0] == NULL) return ((void **)sb)[3];
    return NULL;
}
size_t CMSampleBufferGetTotalSampleSize(void *sb) {
    void *bb = CMSampleBufferGetDataBuffer(sb);
    return CMBlockBufferGetDataLength(bb);
}
void CMSampleBufferInvalidate(void *sb) { (void)sb; }
void CMSampleBufferRelease(void *sb) {
    if (!sb) return;
    void *bb = ((void **)sb)[0];
    if (bb) { void *data = ((void **)bb)[0]; if (data) free(data); free(bb); }
    free(sb);
}

/* kCMTimeZero / kCMTimeInvalid / kCMTimePositiveInfinity constants (CoreMedia). */
typedef struct { long long value; int timescale; unsigned int flags; long long epoch; } DWCMTime2;
const DWCMTime2 kCMTimeZero = { 0, 1, 1, 0 };
const DWCMTime2 kCMTimeInvalid = { 0, 0, 0, 0 };
const DWCMTime2 kCMTimePositiveInfinity = { 9223372036854775807LL, 1000000000, 1, 0 };
