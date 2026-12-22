#ifndef DARWULATOR_NSLOCK_H
#define DARWULATOR_NSLOCK_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSLock : NSObject
- (void)lock;
- (void)unlock;
- (BOOL)tryLock;
- (void)setName:(const char *)name;
@end
@interface NSRecursiveLock : NSObject
- (void)lock;
- (void)unlock;
- (BOOL)tryLock;
- (void)setName:(const char *)name;
@end
@interface NSCondition : NSObject
- (void)lock;
- (void)unlock;
- (void)wait;
- (void)signal;
- (void)broadcast;
@end
#endif
