#ifndef DARWULATOR_NSSET_H
#define DARWULATOR_NSSET_H
#import <Foundation/NSObject.h>
@class NSArray;
@interface NSSet : NSObject
+ (instancetype)setWithArray:(NSArray *)a;
- (void)add:(NSObject *)o;
- (unsigned long)count;
- (BOOL)contains:(NSObject *)o;
- (NSObject *)objectAt:(long)i;
@end
@interface NSMutableSet : NSSet
@end
#endif
