#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
int AVAudioSessionSetCategory2(void *s, void *cat, unsigned long opts, void **err) { return 0; }
void *AVAudioSessionCategoryPlayback(void) { return (void*)"AVAudioSessionCategoryPlayback"; }
void *AVAudioSessionCategoryAmbient(void) { return (void*)"AVAudioSessionCategoryAmbient"; }
void *AVAudioSessionCategoryRecord(void) { return (void*)"AVAudioSessionCategoryRecord"; }
void *AVAudioSessionModeDefault(void) { return (void*)"AVAudioSessionModeDefault"; }
