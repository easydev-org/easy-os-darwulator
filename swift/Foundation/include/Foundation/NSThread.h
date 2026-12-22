#ifndef DARWULATOR_NSTHREAD_H
#define DARWULATOR_NSTHREAD_H
#import <Foundation/NSObject.h>
@interface NSThread : NSObject
+ (BOOL)isMainThread;
+ (instancetype)currentThread;
- (BOOL)isMain;
+ (void)sleepForTimeInterval:(double)s;
@end
#endif
