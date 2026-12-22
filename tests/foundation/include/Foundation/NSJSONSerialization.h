#ifndef DARWULATOR_NSJSONSERIALIZATION_H
#define DARWULATOR_NSJSONSERIALIZATION_H
#import <Foundation/NSObject.h>
@class NSData;
@interface NSJSONSerialization : NSObject
+ (NSObject *)JSONObjectWithData:(NSData *)data options:(long)options;
+ (NSData *)dataWithJSONObject:(NSObject *)obj options:(long)options;
@end
#endif
