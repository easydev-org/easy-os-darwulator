#ifndef DARWULATOR_NSRUNLOOP_H
#define DARWULATOR_NSRUNLOOP_H
#import <Foundation/NSObject.h>
@interface NSRunLoop : NSObject
+ (instancetype)currentRunLoop;
+ (instancetype)mainRunLoop;
- (long)runOnce:(double)seconds;
- (long)runUntil:(double)seconds;
@end
@interface NSTimer : NSObject
- (instancetype)initWithInterval:(double)interval target:(NSObject *)target selector:(const char *)selector;
- (void)schedule;
- (long)fired;
@end
#endif
