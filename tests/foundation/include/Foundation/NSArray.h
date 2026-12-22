#ifndef DARWULATOR_NSARRAY_H
#define DARWULATOR_NSARRAY_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSNumber;
@interface NSArray : NSObject
- (unsigned long)count;
- (void)addString:(NSString *)s;
- (void)addNumber:(NSNumber *)n;
- (void)addObject:(NSObject *)o;
- (NSString *)stringAt:(long)i;
- (NSNumber *)numberAt:(long)i;
- (NSObject *)objectAt:(long)i;
- (void)removeAll;
@end
@interface NSMutableArray : NSArray
@end
#endif
