// P24 robustness: ObjC object live-count/leak hook, NSZombie-style detection.
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

extern unsigned long long dw_objc_live_count(void);
extern void dw_objc_live_reset(void);

@interface P24Obj : NSObject
@property (nonatomic) int tag;
@end
@implementation P24Obj
@end

int main(void) {
    const char *mode = getenv("P24_MODE");
    if (mode && strcmp(mode, "zombie") == 0) {
        P24Obj *z = [[P24Obj alloc] init];
        [z release];
        fprintf(stderr, "zombie=sending\n");
        fflush(stderr);
        int t = z.tag;
        printf("zombie=survived tag=%d\n", t);
        return 0;
    }
    dw_objc_live_reset();
    unsigned long long c0 = dw_objc_live_count();
    P24Obj *a = [[P24Obj alloc] init];
    P24Obj *b = [[P24Obj alloc] init];
    a.tag = 1; b.tag = 2;
    unsigned long long c1 = dw_objc_live_count();
    [a release];
    unsigned long long c2 = dw_objc_live_count();
    [b release];
    unsigned long long c3 = dw_objc_live_count();
    printf("leak=before=%llu alloc=%llu after1=%llu after2=%llu\n", c0, c1, c2, c3);
    return 0;
}
