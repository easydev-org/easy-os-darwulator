#import <Foundation/Foundation.h>

extern int printf(const char *, ...);

int main(void) {
    NSString *s = [[NSString alloc] initWithUTF8String:"hdr-decl"];
    NSNumber *n = [[NSNumber alloc] initWithInt64:42];
    NSArray *a = [[NSArray alloc] init];
    [a addString:s];
    [a addNumber:n];
    printf("hdrC=%s len=%lu n=%lld arr=%lu\n",
           [s UTF8String], (unsigned long)[s length], [n intValue], (unsigned long)[a count]);
    NSDateFormatter *df = [[NSDateFormatter alloc] init];
    [df setDateFormat:"yyyy-MM-dd"];
    NSDate *d = [[NSDate alloc] initWithTimeIntervalSince1970:1714521600.0];
    printf("hdrD=%s\n", [[df stringFromDate:d] UTF8String]);
    NSDictionary *dict = [[NSDictionary alloc] init];
    [dict setString:s :s];
    printf("hdrE=%s\n", [[dict stringForKey:s] UTF8String]);

    // Newly declared headers: NSLock, NSURLComponents, NSIndexSet, NSByteCountFormatter
    NSLock *lock = [[NSLock alloc] init];
    [lock lock];
    [lock unlock];
    NSString *us = [[NSString alloc] initWithUTF8String:"https://example.com:8443/p?x=1&y=2"];
    NSURLComponents *uc = [NSURLComponents componentsWithString:us];
    printf("hdrF=%s %s %s %ld\n", [[uc scheme] UTF8String], [[uc host] UTF8String],
           [[uc path] UTF8String], (long)[[uc port] intValue]);
    NSIndexSet *is = [NSIndexSet indexSetWithIndex:3];
    printf("hdrG=%d %d\n", (int)[is containsIndex:3], (int)[lock tryLock]);
    return 0;
}
