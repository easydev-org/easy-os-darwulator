#ifndef DARWULATOR_NSURLSESSION_H
#define DARWULATOR_NSURLSESSION_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSData;
@class NSDictionary;
@class NSURL;
@interface NSURLRequest : NSObject
- (instancetype)initWithURL:(NSURL *)url;
- (void)setHTTPMethod:(NSString *)m;
- (void)setHTTPBody:(NSData *)d;
- (void)setTimeoutInterval:(double)t;
@end
@interface NSURLResponse : NSObject
- (long)statusCode;
@end
@interface NSURLSession : NSObject
+ (instancetype)sharedSession;
@end
#endif
