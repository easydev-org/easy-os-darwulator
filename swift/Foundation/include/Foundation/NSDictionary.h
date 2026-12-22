#ifndef DARWULATOR_NSDICTIONARY_H
#define DARWULATOR_NSDICTIONARY_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSNumber;
@interface NSDictionary : NSObject
- (unsigned long)count;
- (void)setString:(NSString *)key :(NSString *)value;
- (void)setNumber:(NSString *)key :(NSNumber *)value;
- (void)setObject:(NSObject *)obj forKey:(NSString *)key;
- (NSString *)stringForKey:(NSString *)key;
- (NSNumber *)numberForKey:(NSString *)key;
- (NSObject *)objectForKey:(NSString *)key;
- (void)removeObjectForKey:(NSString *)key;
@end
@interface NSMutableDictionary : NSDictionary
@end
#endif
