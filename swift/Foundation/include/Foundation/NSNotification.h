#ifndef DARWULATOR_NSNOTIFICATION_H
#define DARWULATOR_NSNOTIFICATION_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSDictionary;
@class NSOperationQueue;
@interface NSNotification : NSObject
- (instancetype)initWithName:(NSString *)name object:(NSObject *)object userInfo:(NSDictionary *)userInfo;
- (NSString *)name;
- (NSObject *)object;
- (NSDictionary *)userInfo;
@end
@interface NSNotificationCenter : NSObject
+ (instancetype)defaultCenter;
+ (instancetype)localCenter;
- (void)postNotificationName:(NSString *)name;
- (void)postNotificationName:(NSString *)name object:(NSObject *)object;
- (void)postNotification:(NSNotification *)note;
- (void)addObserver:(NSObject *)observer selector:(const char *)sel name:(NSString *)name object:(NSObject *)object;
- (NSObject *)addObserverForName:(NSString *)name object:(NSObject *)object queue:(NSOperationQueue *)queue usingBlock:(void (^)(NSNotification *))block;
- (void)removeObserver:(NSObject *)observer;
@end
@interface NSOperationQueue : NSObject
+ (instancetype)mainQueue;
+ (instancetype)currentQueue;
- (const char *)name;
- (void)addOperationWithBlock:(void (^)(void))block;
- (void)addOperation:(id)op;
- (long)operationCount;
- (void)cancelAllOperations;
- (void)waitUntilAllOperationsAreFinished;
@end
#endif
