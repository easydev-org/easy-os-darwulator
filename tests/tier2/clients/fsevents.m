// FSEvents: real directory watching (polling thread) — create/modify/delete
// events are delivered with the expected FSEventStreamEventFlags.
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <sys/stat.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreServices/CoreServices.h>

static int g_events = 0;
static int g_created = 0, g_modified = 0, g_removed = 0;
static char g_last[512];

static void cb(ConstFSEventStreamRef stream, void *info, size_t numEvents, void *eventPaths,
               const FSEventStreamEventFlags eventFlags[], const FSEventStreamEventId eventIds[]) {
    (void)stream; (void)info; (void)eventIds;
    char **paths = (char **)eventPaths;
    for (size_t i = 0; i < numEvents; i++) {
        g_events++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemCreated) g_created++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemModified) g_modified++;
        if (eventFlags[i] & kFSEventStreamEventFlagItemRemoved) g_removed++;
        snprintf(g_last, sizeof(g_last), "%s", paths[i] ? paths[i] : "");
    }
}

int main(void) {
    @autoreleasepool {
        const char *dir = getenv("DW_FSE_DIR");
        if (!dir) dir = "/tmp/dw_fse_dir";
        mkdir(dir, 0755);
        (void)0;
        CFStringRef dstr = CFStringCreateWithCString(NULL, dir, kCFStringEncodingUTF8);
        CFMutableArrayRef arr = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
        CFArrayAppendValue(arr, dstr);
        FSEventStreamContext ctx = {0, NULL, NULL, NULL, NULL};
        FSEventStreamRef st = FSEventStreamCreate(NULL, cb, &ctx, arr, kFSEventStreamEventIdSinceNow, 0.05, kFSEventStreamCreateFlagNone);
        printf("create=%d\n", st != NULL);
        if (!st) return 0;
        FSEventStreamScheduleWithRunLoop(st, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
        int started = FSEventStreamStart(st);
        printf("start=%d\n", started);
        char p[512];
        snprintf(p, sizeof(p), "%s/a.txt", dir);
        remove(p);
        FILE *f = fopen(p, "wb"); fputs("hello", f); fclose(f);
        usleep(250000);
        f = fopen(p, "ab"); fputs("world", f); fclose(f);
        usleep(250000);
        remove(p);
        usleep(300000);
        FSEventStreamStop(st);
        FSEventStreamInvalidate(st);
        FSEventStreamRelease(st);
        printf("events=%d created=%d modified=%d removed=%d\n", g_events >= 1 ? 1 : 0, g_created >= 1 ? 1 : 0, g_modified >= 1 ? 1 : 0, g_removed >= 1 ? 1 : 0);
    }
    return 0;
}
