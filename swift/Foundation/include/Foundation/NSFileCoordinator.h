#ifndef DARWULATOR_NSFILECOORDINATOR_H
#define DARWULATOR_NSFILECOORDINATOR_H
#import <Foundation/NSObject.h>
@class NSURL;
@interface NSFileCoordinator : NSObject
- (BOOL)coordinateReadingItemAtURL:(NSURL *)url options:(long)options error:(id *)error byAccessor:(void (^)(NSURL *))accessor;
- (BOOL)coordinateWritingItemAtURL:(NSURL *)url options:(long)options error:(id *)error byAccessor:(void (^)(NSURL *))accessor;
@end
#endif
