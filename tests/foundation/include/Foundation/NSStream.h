#ifndef DARWULATOR_NSSTREAM_H
#define DARWULATOR_NSSTREAM_H
#import <Foundation/NSObject.h>
@class NSData;
@class NSMutableData;
@interface NSStream : NSObject
- (void)open;
- (void)close;
- (long)streamStatus;
- (long long)writeBytes:(const unsigned char *)bytes length:(long)length;
- (long long)readInto:(unsigned char *)buf maxLength:(long)maxLength;
- (NSObject *)propertyForKey:(NSObject *)key;
@end
@interface NSInputStream : NSStream
+ (instancetype)inputStreamWithData:(NSData *)data;
+ (instancetype)inputStreamWithFileAtPath:(const char *)path;
+ (instancetype)inputStreamWithBytes:(const unsigned char *)bytes length:(long)length;
- (BOOL)hasBytesAvailable;
@end
@interface NSOutputStream : NSStream
+ (instancetype)outputStreamToMemory;
+ (instancetype)outputStreamToFileAtPath:(const char *)path;
- (BOOL)hasSpaceAvailable;
@end
#endif
