#ifndef DARWULATOR_NSDATA_H
#define DARWULATOR_NSDATA_H
#import <Foundation/NSObject.h>
@interface NSData : NSObject
- (instancetype)initWithBytes:(const unsigned char *)bytes count:(long)count;
- (instancetype)initWithContentsOfFile:(const char *)path;
- (unsigned long)length;
@property (readonly) const void *bytes;
- (BOOL)writeToFile:(const char *)path;
@end
@interface NSMutableData : NSData
- (instancetype)init;
- (void)appendBytes:(const unsigned char *)bytes length:(long)length;
@end
#endif
