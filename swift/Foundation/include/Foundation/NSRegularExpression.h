#ifndef DARWULATOR_NSREGULAREXPRESSION_H
#define DARWULATOR_NSREGULAREXPRESSION_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSArray;
@interface NSTextCheckingResult : NSObject
- (long)numberOfRanges;
- (NSString *)replacementString;
@end
@interface NSRegularExpression : NSObject
+ (instancetype)regularExpressionWithPattern:(const char *)pattern options:(unsigned long)options;
- (unsigned long)numberOfMatchesInString:(NSString *)s options:(unsigned long)options;
- (NSString *)stringByReplacingMatchesInString:(NSString *)s options:(unsigned long)options withTemplate:(NSString *)t;
@end
#endif
