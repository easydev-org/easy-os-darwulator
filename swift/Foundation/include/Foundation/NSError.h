#ifndef DARWULATOR_NSERROR_H
#define DARWULATOR_NSERROR_H
#import <Foundation/NSObject.h>
@class NSDictionary;
@class NSString;
@interface NSError : NSObject
- (instancetype)initWithDomain:(const char *)domain code:(long long)code userInfo:(NSDictionary *)userInfo;
+ (instancetype)errorWithDomain:(const char *)domain code:(long long)code userInfo:(NSDictionary *)userInfo;
- (long long)errorCode;
- (const char *)errorDomain;
- (NSDictionary *)userInfoDict;
- (NSString *)localizedDescription;
- (NSString *)localizedFailureReason;
@end
#endif
