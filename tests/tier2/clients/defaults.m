// NSUserDefaults standard defaults: write -> persist to a plist -> a fresh
// process reads it back (run.sh invokes the binary twice with the same path).
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>
int main(void) {
    @autoreleasepool {
        const char *mode = getenv("DW_UD_MODE");
        if (!mode) mode = "write";
        NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
        if (strcmp(mode, "write") == 0) {
            [d setObject:@"value1" forKey:@"key1"];
            [d setInteger:42 forKey:@"answer"];
            [d setBool:YES forKey:@"flag"];
            printf("saved=%s %ld %d sync=%d\n", [[d stringForKey:@"key1"] UTF8String], (long)[d integerForKey:@"answer"], [d boolForKey:@"flag"] ? 1 : 0, [d synchronize] ? 1 : 0);
        } else {
            printf("loaded=%s %ld %d\n", [[d stringForKey:@"key1"] UTF8String], (long)[d integerForKey:@"answer"], [d boolForKey:@"flag"] ? 1 : 0);
        }
    }
    return 0;
}
