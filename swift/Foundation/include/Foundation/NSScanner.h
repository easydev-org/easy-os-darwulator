#ifndef DARWULATOR_NSSCANNER_H
#define DARWULATOR_NSSCANNER_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSScanner : NSObject
- (instancetype)initWithString:(NSString *)s;
+ (instancetype)scannerWithString:(NSString *)s;
- (NSString *)string;
- (BOOL)isAtEnd;
- (long)scanLocation;
- (void)setScanLocation:(long)i;
- (BOOL)scanInt:(int *)out;
- (BOOL)scanLongLong:(long long *)out;
- (BOOL)scanDouble:(double *)out;
- (BOOL)scanString:(NSString *)s intoString:(NSObject **)out;
@end
#endif
