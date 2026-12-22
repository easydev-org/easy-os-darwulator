#ifndef DARWULATOR_NSFILEHANDLE_H
#define DARWULATOR_NSFILEHANDLE_H
#import <Foundation/NSObject.h>
@class NSData;
@interface NSFileHandle : NSObject
- (instancetype)initWithContentsOfFile:(const char *)path;
+ (instancetype)fileHandleForReadingAtPath:(const char *)path;
- (NSData *)readDataOfLength:(long)n;
- (NSData *)readDataToEndOfFile;
- (BOOL)seekToOffset:(long)o;
- (long)offsetInFile;
- (void)closeFile;
@end
#endif
