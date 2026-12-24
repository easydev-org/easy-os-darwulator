#ifndef DARWULATOR_FOUNDATION_NSOBJECT_H
#define DARWULATOR_FOUNDATION_NSOBJECT_H

/* Core Foundation/Objective-C scalar types (Darwin ABI). */
typedef struct objc_class *Class;
typedef struct objc_object { Class isa; } *id;
typedef struct objc_selector *SEL;
@class NSString;
typedef signed char BOOL;
#define YES ((BOOL)1)
#define NO ((BOOL)0)
#define nil ((id)0)

/* Root class declaration. The implementation (class/metaclass, methods and
 * the instance-size/refcount header) is provided by the Rust objc4 runtime;
 * other Foundation classes are declared in Swift (`@objc`) in Foundation.swift. */
__attribute__((objc_root_class))
@interface NSObject {
    Class isa;
}
+ (instancetype)alloc;
- (instancetype)init;
- (void)dealloc;
+ (Class)class;
- (Class)class;
- (BOOL)isKindOfClass:(Class)c;
- (BOOL)respondsToSelector:(SEL)s;
- (id)retain;
- (void)release;
- (id)autorelease;
- (NSString *)className;
- (id)forwardingTargetForSelector:(SEL)aSelector;
- (void)didChangeValueForKey:(NSString *)key;
@end

#endif
