#ifndef DARWULATOR_NSURLCOMPONENTS_H
#define DARWULATOR_NSURLCOMPONENTS_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSArray;
@class NSNumber;
@class NSURL;
@interface NSURLQueryItem : NSObject
- (instancetype)initWithName:(NSString *)name value:(NSString *)value;
- (NSString *)name;
- (NSString *)value;
@end
@interface NSURLComponents : NSObject
- (nonnull instancetype)init;
+ (instancetype)componentsWithString:(NSString *)s;
- (instancetype)initWithString:(NSString *)s;
- (NSString *)scheme;
- (void)setScheme:(NSString *)s;
- (NSString *)host;
- (void)setHost:(NSString *)s;
- (NSNumber *)port;
- (void)setPort:(NSNumber *)n;
- (NSString *)path;
- (void)setPath:(NSString *)s;
- (NSString *)query;
- (void)setQuery:(NSString *)s;
- (NSString *)fragment;
- (void)setFragment:(NSString *)s;
- (NSString *)string;
- (NSURL *)URL;
- (NSArray *)queryItems;
- (void)setQueryItems:(NSArray *)items;
@end
#endif
