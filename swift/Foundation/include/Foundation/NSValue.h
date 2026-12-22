#ifndef DARWULATOR_NSVALUE_H
#define DARWULATOR_NSVALUE_H
#import <Foundation/NSObject.h>
@interface NSValue : NSObject
@end
@interface NSNumber : NSValue
- (instancetype)initWithInt64:(long long)value;
- (instancetype)initWithDouble:(double)value;
- (instancetype)initWithBool:(BOOL)value;
- (long long)intValue;
- (double)doubleValue;
- (BOOL)boolValue;
- (BOOL)isFloat;
@end
#endif
