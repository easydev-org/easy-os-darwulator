#import <Foundation/Foundation.h>

static int g_load_count = 0;

@interface P15LoadProbe : NSObject
@end
@implementation P15LoadProbe
+ (void)load { g_load_count = 42; }
@end

@interface P15OtherException : NSException
@end
@implementation P15OtherException
@end

static void inner(void) {
    [NSException raise:@"X" format:@"bad %d", 7];
}

static void middle(void) {
    inner();
}

int main(void) {
    @autoreleasepool {
        NSString *s = [NSString stringWithUTF8String:"hello objc"];
        printf("len=%lu\n", (unsigned long)[s length]);
        printf("load=%d\n", g_load_count);
        int caught = 0;
        @try {
            middle();
        } @catch (NSException *e) {
            caught = 1;
            printf("caught %s %s\n", [[e name] UTF8String], [[e reason] UTF8String]);
        } @finally {
            printf("finally\n");
        }
        printf("caught=%d\n", caught);
        @try {
            @try {
                [NSException raise:@"R" format:@"re %@", @"throw"];
            } @catch (NSException *e) {
                printf("inner=%s\n", [[e reason] UTF8String]);
                @throw e;
            }
        } @catch (NSException *e2) {
            printf("outer=%s\n", [[e2 name] UTF8String]);
        }
        @try {
            @try {
                [NSException raise:@"S" format:@"sib"];
            } @catch (P15OtherException *re) {
                printf("wrong\n");
            }
        } @catch (NSException *e3) {
            printf("sibling=%s\n", [[e3 name] UTF8String]);
        }
    }
    return 0;
}
