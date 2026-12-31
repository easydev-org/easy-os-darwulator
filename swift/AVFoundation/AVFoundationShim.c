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
void *AVAssetExportPresetHighestQuality(void) { return (void*)"AVAssetExportPresetHighestQuality"; }
void *AVAssetExportPresetPassthrough(void) { return (void*)"AVAssetExportPresetPassthrough"; }
void *AVFileTypeMPEG4(void) { return (void*)"public.mpeg-4"; }
void *AVFileTypeQuickTimeMovie(void) { return (void*)"com.apple.quicktime-movie"; }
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
