#ifndef DARWULATOR_NSKEYEDARCHIVER_H
#define DARWULATOR_NSKEYEDARCHIVER_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSData;
@class NSDictionary;
@interface NSKeyedArchiver : NSObject
- (instancetype)init;
- (void)encodeObject:(NSObject *)obj forKey:(NSString *)key;
- (void)finishEncoding;
- (NSData *)archivedData;
+ (NSData *)archivedDataWithRootObject:(NSObject *)root;
+ (NSData *)archivedDataWithRootObject:(NSObject *)root requiringSecureCoding:(BOOL)secure;
- (void)setRequiresSecureCoding:(BOOL)v;
@end
@interface NSKeyedUnarchiver : NSObject
- (instancetype)initForReadingWithData:(NSData *)data;
- (NSObject *)decodeObjectForKey:(NSString *)key;
- (NSObject *)decodeTopLevelObject;
- (BOOL)containsValueForKey:(NSString *)key;
+ (NSObject *)unarchiveTopLevelObjectWithData:(NSData *)data;
- (void)setRequiresSecureCoding:(BOOL)v;
@end
#endif
