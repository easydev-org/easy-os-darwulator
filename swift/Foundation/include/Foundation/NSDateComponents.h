#ifndef DARWULATOR_NSDATECOMPONENTS_H
#define DARWULATOR_NSDATECOMPONENTS_H
#import <Foundation/NSObject.h>
@class NSDate;
@interface NSDateComponents : NSObject
- (long)year;
- (long)month;
- (long)day;
- (long)hour;
- (long)minute;
- (long)second;
- (void)setYear:(long)v;
- (void)setMonth:(long)v;
- (void)setDay:(long)v;
- (void)setHour:(long)v;
- (void)setMinute:(long)v;
- (void)setSecond:(long)v;
@end
@interface NSCalendar : NSObject
+ (instancetype)currentCalendar;
- (NSDateComponents *)components:(unsigned long)units fromDate:(NSDate *)date;
- (NSDate *)dateFromComponents:(NSDateComponents *)comps;
- (void)setTimeZoneOffset:(long)seconds;
@end
@interface NSDateComponentsFormatter : NSObject
- (NSString *)stringFromTimeInterval:(double)ti;
@end
#endif
