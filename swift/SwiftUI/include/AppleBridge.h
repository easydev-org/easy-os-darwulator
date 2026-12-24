// P27.3w: Objective-C declarations whose Swift manglings must match the Apple SDK
// ABI (`__C.NSTextContentType` / `__C.AXCustomContentImportance`).
#ifndef DW_APPLE_BRIDGE_H
#define DW_APPLE_BRIDGE_H

typedef unsigned long NSUInteger;
@class NSString;

typedef NSString *NSTextContentType __attribute__((swift_wrapper(enum)));

typedef enum AXCustomContentImportance : NSUInteger {
    AXCustomContentImportanceDefault = 0,
    AXCustomContentImportanceHigh = 1,
} AXCustomContentImportance;

#endif
