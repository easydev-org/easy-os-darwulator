// P3.5 packaging gate (ObjC): NSBundle .app layout + Info.plist
// (CFBundleIdentifier/name/version, pathForResource), NSProcessInfo OS
// version 26.x, posix_spawn child process, Security code-signing API
// surface (SecStaticCodeCreateWithPath / CheckValidity permissive path).
#import <Foundation/Foundation.h>
#import <Security/Security.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/wait.h>
#include <spawn.h>

extern char **environ;

int main(void) {
    @autoreleasepool {
        // ---- bundle from DW_GUEST_EXE (or the default synthetic bundle) ----
        NSBundle *b = [NSBundle mainBundle];
        NSString *bid = [b bundleIdentifier];
        NSDictionary *info = [b infoDictionary];
        NSString *name = [info objectForKey:@"CFBundleName"];
        NSString *ver = [info objectForKey:@"CFBundleShortVersionString"];
        NSString *res = [b pathForResource:@"hello" ofType:@"txt"];
        printf("bundle=bid=%s name=%s ver=%s res=%d\n",
               bid ? [bid UTF8String] : "(nil)",
               name ? [name UTF8String] : "(nil)",
               ver ? [ver UTF8String] : "(nil)",
               res != nil ? 1 : 0);

        // ---- OS version (26.x) ----
        NSString *vs = [[NSProcessInfo processInfo] operatingSystemVersionString];
        printf("os=str=%s\n", vs ? [vs UTF8String] : "(nil)");

        // ---- posix_spawn a child (/bin/sh -c echo) and wait ----
        const char *td = getenv("TMPDIR"); if (!td || !*td) td = "/tmp";
        NSString *tmp = [[NSString stringWithUTF8String:td] stringByAppendingPathComponent:@"dw_modern_sys_spawn.txt"];
        const char *tpath = [tmp UTF8String];
        char cmd[512];
        snprintf(cmd, sizeof cmd, "echo spawned-ok > '%s'", tpath);
        char *argv[] = { "/bin/sh", "-c", cmd, NULL };
        pid_t pid = 0;
        int rc = posix_spawn(&pid, "/bin/sh", NULL, NULL, argv, environ);
        int status = 0;
        if (pid > 0) waitpid(pid, &status, 0);
        NSString *out = [NSString stringWithContentsOfFile:tmp encoding:NSUTF8StringEncoding error:NULL];
        printf("spawn=rc=%d pid=%d out=%s\n", rc, pid > 0 ? 1 : 0,
               out ? [[out stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] UTF8String] : "(nil)");

        // ---- code signing API surface (no signature -> permissive result) ----
        SecStaticCodeRef code = NULL;
        NSURL *u = [NSURL fileURLWithPath:@"/bin/sh"];
        OSStatus st = SecStaticCodeCreateWithPath((__bridge CFURLRef)u, kSecCSDefaultFlags, &code);
        OSStatus valid = code ? SecStaticCodeCheckValidity(code, kSecCSDefaultFlags, NULL) : -1;
        printf("codesign=create=%d code=%d check=%d\n", (int)st, code != NULL ? 1 : 0, (int)valid);
        // no-signature path: SecStaticCodeCreateWithPath succeeds for a real
        // file; CheckValidity reports a non-zero (unsigned) status without
        // crashing.  Unimplemented weak stubs return 0; both are acceptable.
        (void)st;
        printf("SYS_PROBE_DONE\n");
    }
    return 0;
}
