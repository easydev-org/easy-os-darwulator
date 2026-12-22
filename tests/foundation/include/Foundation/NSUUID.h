#ifndef DARWULATOR_NSUUID_H
#define DARWULATOR_NSUUID_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSUUID : NSObject
- (NSString *)uuidString;
- (long)getBytes:(unsigned char *)out;
@end
#endif
