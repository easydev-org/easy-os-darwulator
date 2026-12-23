#ifndef DARWULATOR_NSBUNDLE_H
#define DARWULATOR_NSBUNDLE_H
#import <Foundation/NSObject.h>
@class NSString;

/* NSBundle is an Objective-C class in the Foundation Clang module (so Swift
 * references mangle as So8NSBundleC, matching Apple ABI). The class object is
 * provided by the Rust objc4 runtime; methods live in Foundation.swift
 * extensions, which compile to categories on this class. */
@interface NSBundle : NSObject
@end
#endif
