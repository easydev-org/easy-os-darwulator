// LaunchServices `open`: LSOpenCFURLRef on a .app bundle reads
// Contents/Info.plist's CFBundleExecutable and really spawns it (under
// darwulator-rt), and reports a proper error for a missing path.
#import <Foundation/Foundation.h>
#import <CoreServices/CoreServices.h>
#include <stdio.h>
#include <unistd.h>
int main(void) {
    @autoreleasepool {
        const char *app = getenv("DW_LAUNCH_APP");
        const char *marker = getenv("DW_LAUNCH_MARKER");
        if (!app) app = "/tmp/dw_launch_Demo.app";
        if (!marker) marker = "/tmp/dw_launch_ran.txt";
        // Wait for the marker the launched app writes (it runs under darwulator-rt).
        unlink(marker);
        CFURLRef u = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)app, (CFIndex)strlen(app), true);
        OSStatus st = LSOpenCFURLRef(u, NULL);
        printf("launch=%d\n", (int)st);
        int seen = 0;
        for (int i = 0; i < 500; i++) {
            FILE *f = fopen(marker, "rb");
            if (f) { char b[64] = {0}; size_t n = fread(b, 1, sizeof b - 1, f); fclose(f); if (n > 0) { seen = 1; printf("marker=%s\n", b); break; } }
            usleep(10000);
        }
        printf("ran=%d\n", seen);
        CFURLRef missing = CFURLCreateFromFileSystemRepresentation(NULL, (const UInt8 *)"/tmp/dw_launch_Missing_xyz.app", 30, true);
        printf("missing=%d\n", (int)LSOpenCFURLRef(missing, NULL));
    }
    return 0;
}
