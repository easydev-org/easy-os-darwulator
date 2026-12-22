#ifndef DARWULATOR_NSDATE_H
#define DARWULATOR_NSDATE_H
#import <Foundation/NSObject.h>
@interface NSDate : NSObject
- (instancetype)init;
- (instancetype)initWithTimeIntervalSince1970:(double)v;
+ (instancetype)date;
- (double)timeIntervalSince1970;
- (long)compare:(NSDate *)other;
@end
#endif
