#ifndef DARWULATOR_NSOPERATION_H
#define DARWULATOR_NSOPERATION_H
#import <Foundation/NSObject.h>
@class NSArray;
@interface NSOperation : NSObject
- (void)start;
- (void)main;
- (void)cancel;
- (BOOL)isCancelled;
- (BOOL)isFinished;
- (BOOL)isReady;
- (void)addDependency:(NSOperation *)op;
- (void)waitUntilFinished;
- (void)setCompletionBlock:(void (^)(void))block;
@end
@interface NSBlockOperation : NSOperation
+ (instancetype)blockOperationWithBlock:(void (^)(void))block;
- (void)addExecutionBlock:(void (^)(void))block;
@end
#endif
