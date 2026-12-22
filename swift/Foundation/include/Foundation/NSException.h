#ifndef DARWULATOR_NSEXCEPTION_H
#define DARWULATOR_NSEXCEPTION_H
#import <Foundation/NSObject.h>
@interface NSException : NSObject
- (instancetype)initWithName:(const char *)name reason:(const char *)reason;
- (const char *)name;
- (const char *)reason;
@end
#endif
