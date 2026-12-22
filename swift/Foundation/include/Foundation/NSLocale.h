#ifndef DARWULATOR_NSLOCALE_H
#define DARWULATOR_NSLOCALE_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSLocale : NSObject
+ (instancetype)currentLocale;
+ (instancetype)localeWithLocaleIdentifier:(const char *)id;
- (NSString *)localeIdentifier;
- (NSString *)languageCode;
- (NSString *)regionCode;
@end
#endif
