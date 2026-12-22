#ifndef DARWULATOR_NSBUNDLE_H
#define DARWULATOR_NSBUNDLE_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSBundle : NSObject
+ (instancetype)mainBundle;
- (const char *)bundlePath;
- (const char *)resourcePath;
- (const char *)pathForResource:(NSString *)name;
@end
#endif
