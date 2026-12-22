#ifndef DARWULATOR_NSINDEXSET_H
#define DARWULATOR_NSINDEXSET_H
#import <Foundation/NSObject.h>
@interface NSIndexSet : NSObject
+ (instancetype)indexSetWithIndex:(long)i;
+ (instancetype)indexSetWithIndexesInRange:(long)location :(long)length;
- (unsigned long)count;
- (BOOL)containsIndex:(long)i;
- (long)firstIndex;
- (long)lastIndex;
@end
@interface NSMutableIndexSet : NSIndexSet
- (void)addIndex:(long)i;
- (void)removeIndex:(long)i;
@end
#endif
