// P27.3w: Objective-C declarations whose Swift manglings must match the Apple SDK
// ABI (`__C.AXCustomContentImportance`; NSTextContentType now comes from AppKit).
#ifndef DW_APPLE_BRIDGE_H
#define DW_APPLE_BRIDGE_H

typedef unsigned long NSUInteger;
@class NSString;

typedef enum AXCustomContentImportance : NSUInteger {
    AXCustomContentImportanceDefault = 0,
    AXCustomContentImportanceHigh = 1,
} AXCustomContentImportance;

#endif
