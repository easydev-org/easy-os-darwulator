#ifndef DARWULATOR_NSUSERDEFAULTS_H
#define DARWULATOR_NSUSERDEFAULTS_H
#import <Foundation/NSObject.h>
@class NSString;
@interface NSUserDefaults : NSObject
+ (instancetype)standardUserDefaults;
- (void)setString:(NSString *)value forKey:(NSString *)key;
- (void)setInteger:(long long)value forKey:(NSString *)key;
- (NSString *)stringForKey:(NSString *)key;
- (long long)integerForKey:(NSString *)key;
- (void)removeObjectForKey:(NSString *)key;
- (BOOL)synchronizeToPath:(const char *)path;
- (BOOL)loadFromPath:(const char *)path;
- (BOOL)synchronize;
@end
#endif
