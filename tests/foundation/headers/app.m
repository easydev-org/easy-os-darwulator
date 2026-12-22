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
    return 0;
}
