#ifndef DARWULATOR_NSORDEREDSET_H
#define DARWULATOR_NSORDEREDSET_H
#import <Foundation/NSObject.h>
@class NSArray;
@class NSSet;
@interface NSOrderedSet : NSObject
+ (instancetype)orderedSetWithArray:(NSArray *)a;
- (unsigned long)count;
- (NSObject *)objectAtIndex:(long)i;
- (NSObject *)firstObject;
- (NSObject *)lastObject;
- (BOOL)containsObject:(NSObject *)o;
- (long)indexOfObject:(NSObject *)o;
- (NSArray *)array;
- (NSSet *)set;
@end
@interface NSMutableOrderedSet : NSOrderedSet
- (void)addObject:(NSObject *)o;
- (void)removeObject:(NSObject *)o;
- (void)removeAllObjects;
- (void)insertObject:(NSObject *)o atIndex:(long)i;
@end
#endif
