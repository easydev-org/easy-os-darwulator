#ifndef DARWULATOR_NSPROCESSINFO_H
#define DARWULATOR_NSPROCESSINFO_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSArray;
@interface NSProcessInfo : NSObject
+ (instancetype)processInfo;
- (NSString *)processName;
- (long)argumentCount;
- (NSArray *)arguments;
@end
#endif
