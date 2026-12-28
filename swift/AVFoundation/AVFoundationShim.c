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
