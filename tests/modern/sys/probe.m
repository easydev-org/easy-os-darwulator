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
        // ---- P3.5: standard directory search paths + app containers ----
        NSFileManager *fm = [NSFileManager defaultManager];
        NSString *home = NSProcessInfo.processInfo.environment[@"HOME"];
        if (!home) home = @"/tmp";
        NSArray *urls = [fm URLsForDirectory:NSApplicationSupportDirectory inDomains:NSUserDomainMask];
        NSString *dirPath = nil;
        NSError *err = nil;
        NSURL *appSup = [fm URLForDirectory:NSApplicationSupportDirectory inDomain:NSUserDomainMask
                          appropriateForURL:nil create:YES error:&err];
        NSURL *caches = [fm URLForDirectory:NSCachesDirectory inDomain:NSUserDomainMask
                           appropriateForURL:nil create:YES error:&err];
        NSURL *trash = [fm URLForDirectory:NSTrashDirectory inDomain:NSUserDomainMask
                          appropriateForURL:nil create:NO error:&err];
        NSString *wantSup = [home stringByAppendingPathComponent:@"Library/Application Support"];
        NSString *wantCaches = [home stringByAppendingPathComponent:@"Library/Caches"];
        NSString *wantTrash = [home stringByAppendingPathComponent:@".Trash"];
        if (appSup) dirPath = [appSup path];
        printf("dirs=count=%lu sup=%d caches=%d trash=%d exists=%d\n",
               (unsigned long)[urls count],
               dirPath && [dirPath isEqualToString:wantSup] ? 1 : 0,
               caches && [[caches path] isEqualToString:wantCaches] ? 1 : 0,
               trash && [[trash path] isEqualToString:wantTrash] ? 1 : 0,
               dirPath ? [fm fileExistsAtPath:dirPath] : 0);

        // ---- P3.5: per-app container + NSUserDefaults persistence ----
        NSString *bid2 = [b bundleIdentifier];
        NSString *container = [home stringByAppendingPathComponent:
            [NSString stringWithFormat:@"Library/Application Support/%@", bid2]];
        BOOL made = [fm createDirectoryAtPath:container withIntermediateDirectories:YES attributes:nil error:&err];
        BOOL containerOk = made && [fm fileExistsAtPath:container];
        NSString *defsPath = [NSString stringWithFormat:@"%@/dw-sys-defaults.plist", container];
        setenv("DW_DEFAULTS_PATH", [defsPath UTF8String], 1);
        NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
        [d setObject:@"persisted-value" forKey:@"dw.sys.key"];
        [d setInteger:42 forKey:@"dw.sys.num"];
        (void)[d synchronize];
        BOOL wrote = [fm fileExistsAtPath:defsPath];
        printf("container=dir=%d file=%d defaults=%d\n", containerOk ? 1 : 0, wrote ? 1 : 0,
               [[d stringForKey:@"dw.sys.key"] isEqualToString:@"persisted-value"] && [d integerForKey:@"dw.sys.num"] == 42 ? 1 : 0);

        // ---- P3.5: .strings localization (en.lproj / Base.lproj) ----
        NSString *resDir = [[b resourcePath] stringByAppendingPathComponent:@"en.lproj"];
        char mkcmd[1024];
        snprintf(mkcmd, sizeof mkcmd, "mkdir -p '%s'", [resDir UTF8String]);
        if (system(mkcmd) != 0) { /* ignore */ }
        NSString *strings = [resDir stringByAppendingPathComponent:@"Localizable.strings"];
        const char *table = "/* comment */\n\"hello\" = \"Hello, Modern\";\n\"bye\" = \"Bye\";\n";
        FILE *sf = fopen([strings UTF8String], "wb");
        if (sf) { fputs(table, sf); fclose(sf); }
        setenv("DW_APPLE_LANGUAGES", "en", 1);
        NSString *loc = [b localizedStringForKey:@"hello" value:nil table:nil];
        NSString *locFallback = [b localizedStringForKey:@"missing_key" value:@"fallback" table:nil];
        printf("strings=hello=%s fallback=%s\n",
               loc ? [loc UTF8String] : "(nil)", locFallback ? [locFallback UTF8String] : "(nil)");

        printf("SYS_PROBE_DONE\n");
    }
    return 0;
}
