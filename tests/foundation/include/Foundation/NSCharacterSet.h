#ifndef DARWULATOR_NSCHARACTERSET_H
#define DARWULATOR_NSCHARACTERSET_H
#import <Foundation/NSObject.h>
@interface NSCharacterSet : NSObject
+ (instancetype)decimalDigitCharacterSet;
+ (instancetype)letterCharacterSet;
+ (instancetype)alphanumericCharacterSet;
+ (instancetype)whitespaceCharacterSet;
- (BOOL)contains:(unsigned char)c;
@end
#endif
