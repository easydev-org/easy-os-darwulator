#ifndef DARWULATOR_NSPREDICATE_H
#define DARWULATOR_NSPREDICATE_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSArray;
@interface NSPredicate : NSObject
+ (instancetype)predicateWithFormat:(const char *)fmt;
- (BOOL)evaluateWithObject:(NSObject *)o;
@end
@interface NSCompoundPredicate : NSPredicate
+ (instancetype)andPredicateWithSubpredicates:(NSArray *)a;
+ (instancetype)orPredicateWithSubpredicates:(NSArray *)a;
+ (instancetype)notPredicateWithSubpredicate:(NSPredicate *)p;
@end
#endif
