#ifndef DARWULATOR_FOUNDATION_H
#define DARWULATOR_FOUNDATION_H

#import <Foundation/NSObject.h>

/* Darwin Foundation C-ABI bridge symbols exported by the Rust runtime
 * (libsystem + corefoundation crates). Declared for C/ObjC callers. */
typedef const void *CFTypeRef;
extern void CFRelease(CFTypeRef cf);
extern CFTypeRef CFRetain(CFTypeRef cf);

#endif
