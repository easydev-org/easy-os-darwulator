#ifndef DARWULATOR_NSURL_H
#define DARWULATOR_NSURL_H
#import <Foundation/NSObject.h>
@interface NSURL : NSObject
- (instancetype)initWithFilePath:(const char *)path;
- (const char *)path;
- (const char *)lastPathComponent;
- (const char *)pathExtension;
- (const char *)absoluteString;
- (NSURL *)appendingPathComponent:(const char *)comp;
@end
#endif
