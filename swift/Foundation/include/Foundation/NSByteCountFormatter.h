#ifndef DARWULATOR_NSBYTECOUNTFORMATTER_H
#define DARWULATOR_NSBYTECOUNTFORMATTER_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSByteCountFormatter : NSObject
+ (NSString *)stringFromByteCount:(long long)count countStyle:(long)style;
- (NSString *)stringFromByteCount:(long long)count;
- (void)setCountStyle:(long)style;
- (void)setIncludesUnit:(BOOL)v;
@end
#endif
