// P3.4 fs gate: FSEvents inotify backend — create, write (modify), rename
// (moved_from + moved_to pairing) and remove events with ItemIsFile flags.
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/stat.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>

static int g_events = 0, g_created = 0, g_modified = 0, g_renamed = 0, g_removed = 0, g_isfile = 0;
static char g_last[512];

static void cb(ConstFSEventStreamRef stream, void *info, size_t numEvents, void *eventPaths,
               const FSEventStreamEventFlags eventFlags[], const FSEventStreamEventId eventIds[]) {
    (void)stream; (void)info; (void)eventIds;
    char **paths = (char **)eventPaths;
    for (size_t i = 0; i < numEvents; i++) {
        g_events++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemCreated) g_created++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemModified) g_modified++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemRenamed) g_renamed++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemRemoved) g_removed++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemIsFile) g_isfile++;
        snprintf(g_last, sizeof(g_last), "%s", paths[i] ? paths[i] : "");
    }
}

int main(void) {
    const char *dir = getenv("DW_FSE_DIR");
    if (!dir) dir = "/tmp/dw_fse_modern";
    mkdir(dir, 0755);
    CFStringRef dstr = CFStringCreateWithCString(NULL, dir, kCFStringEncodingUTF8);
    CFMutableArrayRef arr = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
    CFArrayAppendValue(arr, dstr);
    FSEventStreamContext ctx = {0, NULL, NULL, NULL, NULL};
    FSEventStreamRef st = FSEventStreamCreate(NULL, cb, &ctx, arr, kFSEventStreamEventIdSinceNow, 0.05, kFSEventStreamCreateFlagNone);
    FSEventStreamScheduleWithRunLoop(st, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    int started = FSEventStreamStart(st);

    char a[512], b[512];
    snprintf(a, sizeof a, "%s/one.txt", dir);
    snprintf(b, sizeof b, "%s/two.txt", dir);
    remove(a); remove(b);
    FILE *f = fopen(a, "wb"); fputs("hello", f); fclose(f);
    usleep(220000);
    f = fopen(a, "ab"); fputs(" world", f); fclose(f);
    usleep(220000);
    rename(a, b);
    usleep(260000);
    remove(b);
    usleep(300000);

    FSEventStreamStop(st);
    FSEventStreamInvalidate(st);
    FSEventStreamRelease(st);
    printf("create=%d start=%d\n", st != NULL, started);
    printf("events=%d created=%d modified=%d renamed=%d removed=%d isfile=%d last=%s\n",
           g_events >= 4 ? 1 : 0, g_created >= 1 ? 1 : 0, g_modified >= 1 ? 1 : 0,
           g_renamed >= 1 ? 1 : 0, g_removed >= 1 ? 1 : 0, g_isfile >= 1 ? 1 : 0,
           strstr(g_last, "two.txt") || strstr(g_last, "one.txt") ? "ok" : g_last);
    printf("FSEVENTS_PROBE_DONE\n");
    return 0;
}
