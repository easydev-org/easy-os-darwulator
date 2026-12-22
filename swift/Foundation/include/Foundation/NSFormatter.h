#ifndef DARWULATOR_NSFORMATTER_H
#define DARWULATOR_NSFORMATTER_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSDate;
@class NSNumber;
@interface NSFormatter : NSObject
@end
@interface NSDateFormatter : NSFormatter
- (void)setDateFormat:(const char *)fmt;
- (NSString *)dateFormat;
- (void)setTimeZoneOffset:(long)seconds;
- (long)timeZoneOffset;
- (void)setLocaleIdentifier:(const char *)id;
- (NSString *)localeIdentifierString;
- (NSString *)stringFromDate:(NSDate *)date;
- (NSDate *)dateFromString:(NSString *)string;
@end
@interface ISO8601DateFormatter : NSFormatter
- (NSString *)stringFromDate:(NSDate *)date;
@end
@interface NSNumberFormatter : NSFormatter
- (void)setUsesGroupingSeparator:(BOOL)v;
- (NSString *)stringFromNumber:(NSNumber *)n;
- (NSNumber *)numberFromString:(NSString *)s;
@end
#endif
