#ifndef DARWULATOR_NSINDEXPATH_H
#define DARWULATOR_NSINDEXPATH_H
#import <Foundation/NSObject.h>
@interface NSIndexPath : NSObject
+ (instancetype)indexPathWithIndex:(long)i;
+ (instancetype)indexPathWithIndexes:(long)i :(long)j;
- (long)indexAt:(long)pos;
- (unsigned long)length;
- (NSIndexPath *)appendingIndex:(long)i;
@end
#endif
