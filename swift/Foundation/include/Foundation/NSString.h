#ifndef DARWULATOR_NSSTRING_H
#define DARWULATOR_NSSTRING_H
#import <Foundation/NSObject.h>
@interface NSString : NSObject
- (instancetype)initWithUTF8String:(const char *)s;
- (const char *)UTF8String;
- (unsigned long)length;
- (BOOL)isEqual:(id)other;
- (instancetype)copy;
- (long)intValue;
- (double)doubleValue;
- (BOOL)writeToFile:(const char *)path;
@end
@interface NSMutableString : NSString
- (void)appendString:(NSString *)other;
@end
#endif
