#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <CoreVideo/CoreVideo.h>

static volatile int frames = 0;
static int sawValid = 0, sawPeriod = 0, sawScalar = 0;
static int cb(CVDisplayLinkRef link, const CVTimeStamp *now, const CVTimeStamp *out, CVOptionFlags flagsIn, CVOptionFlags *flagsOut, void *info) {
    (void)link; (void)flagsIn; (void)flagsOut; (void)info;
    frames++;
    if ((now->flags & kCVTimeStampVideoTimeValid) && (now->flags & kCVTimeStampHostTimeValid)) sawValid = 1;
    if (now->videoTimeScale == 1000000000 && now->videoRefreshPeriod > 0) sawPeriod = 1;
    if (now->rateScalar > 0.5) sawScalar = 1;
    if (out->videoTime > now->videoTime) sawValid = sawValid;
    return 0;
}
int main(void) {
    CVDisplayLinkRef link = NULL;
    int rc = CVDisplayLinkCreateWithActiveCGDisplays(&link);
    printf("create=%d link=%d\n", rc, link != NULL);
    CVTime nom = CVDisplayLinkGetNominalOutputVideoRefreshPeriod(link);
    printf("nominal=%d\n", nom.timeValue == 1 && nom.timeScale == 60 ? 1 : 0);
    int rcNotSet = CVDisplayLinkStart(link);
    printf("startNoCb=%d\n", rcNotSet);
    printf("setcb=%d\n", CVDisplayLinkSetOutputCallback(link, cb, NULL));
    int rcStart = CVDisplayLinkStart(link);
    printf("start=%d running=%d\n", rcStart, CVDisplayLinkIsRunning(link));
    int again = CVDisplayLinkStart(link);
    printf("startAgain=%d\n", again);
    usleep(120000);
    int stoprc = CVDisplayLinkStop(link);
    printf("stop=%d frames=%d valid=%d period=%d scalar=%d runningAfter=%d\n", stoprc, frames >= 3 ? 1 : 0, sawValid, sawPeriod, sawScalar, CVDisplayLinkIsRunning(link));
    printf("stopAgain=%d\n", CVDisplayLinkStop(link));
    int setDispRc = CVDisplayLinkSetCurrentCGDisplay(link, 2);
    unsigned int curDisp = CVDisplayLinkGetCurrentCGDisplay(link);
    printf("setDisplay=%d cur=%u\n", setDispRc, curDisp);
    CVDisplayLinkRelease(link);
    printf("CV_PROBE_DONE\n");
    return 0;
}
