#ifndef DARWULATOR_NSFILEMANAGER_H
#define DARWULATOR_NSFILEMANAGER_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSArray;
@class NSDictionary;
@class NSDate;
@interface NSFileManager : NSObject
+ (instancetype)defaultManager;
- (BOOL)fileExistsAtPath:(const char *)path;
- (BOOL)fileExistsAtPath:(const char *)path isDirectory:(int *)isDir;
- (BOOL)isDirectoryAtPath:(const char *)path;
- (BOOL)createDirectoryAtPath:(const char *)path withIntermediateDirectories:(BOOL)flag;
- (BOOL)removeItemAtPath:(const char *)path;
- (BOOL)copyItemAtPath:(const char *)src toPath:(const char *)dst;
- (BOOL)moveItemAtPath:(const char *)src toPath:(const char *)dst;
- (long long)fileSizeAtPath:(const char *)path;
- (NSDate *)modificationDateAtPath:(const char *)path;
- (NSDictionary *)attributesOfItemAtPath:(const char *)path;
- (NSDictionary *)fileAttributesAtPath:(const char *)path;
- (NSArray *)contentsOfDirectoryAtPath:(const char *)path;
- (BOOL)contentsEqualAtPath:(const char *)p1 andPath:(const char *)p2;
- (const char *)currentDirectoryPath;
@end
#endif
