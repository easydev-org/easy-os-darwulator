#ifndef DARWULATOR_OBJC_MODULE_H
#define DARWULATOR_OBJC_MODULE_H
#include <stdbool.h>
struct ObjCBool { bool value; };
#endif

#ifndef DARWULATOR_OBJC_RUNTIME_H
#define DARWULATOR_OBJC_RUNTIME_H
#include <stdint.h>
typedef void *id;
typedef void *SEL;
typedef void *IMP;
typedef void *Method;
typedef void *Class;
typedef void *Ivar;
typedef void *objc_property_t;
typedef int objc_AssociationPolicy;
typedef signed char BOOL;
#define OBJC_ASSOCIATION_ASSIGN 0
#define OBJC_ASSOCIATION_RETAIN_NONATOMIC 1
#define OBJC_ASSOCIATION_COPY_NONATOMIC 3
#define OBJC_ASSOCIATION_RETAIN 0x301
#define OBJC_ASSOCIATION_COPY 0x303
void objc_setAssociatedObject(id object, const void *key, id value, objc_AssociationPolicy policy);
id objc_getAssociatedObject(id object, const void *key);
void objc_removeAssociatedObjects(id object);
Method class_getInstanceMethod(Class cls, SEL name);
Method class_getClassMethod(Class cls, SEL name);
IMP method_getImplementation(Method m);
IMP method_setImplementation(Method m, IMP imp);
void method_exchangeImplementations(Method m1, Method m2);
SEL method_getName(Method m);
BOOL class_addMethod(Class cls, SEL name, IMP imp, const char *types);
IMP class_replaceMethod(Class cls, SEL name, IMP imp, const char *types);
SEL sel_registerName(const char *str);
const char *sel_getName(SEL sel);
Class object_getClass(id obj);
Class object_setClass(id obj, Class cls);
const char *class_getName(Class cls);
typedef signed char BOOL;
BOOL class_respondsToSelector(Class cls, SEL sel);
id objc_getClass(const char *name);
#endif
