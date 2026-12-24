#ifndef DARWULATOR_FOUNDATION_H
#define DARWULATOR_FOUNDATION_H

#import <Foundation/NSObject.h>
#import <Foundation/NSValue.h>
#import <Foundation/NSString.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSData.h>
#import <Foundation/NSURL.h>
#import <Foundation/NSDate.h>
#import <Foundation/NSError.h>
#import <Foundation/NSFileManager.h>
#import <Foundation/NSNotification.h>
#import <Foundation/NSJSONSerialization.h>
#import <Foundation/NSRunLoop.h>
#import <Foundation/NSUserDefaults.h>
#import <Foundation/NSFileHandle.h>
#import <Foundation/NSFormatter.h>
#import <Foundation/NSStream.h>
#import <Foundation/NSSet.h>
#import <Foundation/NSBundle.h>
#import <Foundation/NSProcessInfo.h>
#import <Foundation/NSThread.h>
#import <Foundation/NSException.h>
#import <Foundation/NSCharacterSet.h>
#import <Foundation/NSEnumerator.h>
#import <Foundation/NSUUID.h>
#import <Foundation/NSIndexPath.h>
#import <Foundation/NSNull.h>
#import <Foundation/NSDecimal.h>

#import <Foundation/NSLock.h>
#import <Foundation/NSURLComponents.h>
#import <Foundation/NSKeyedArchiver.h>
#import <Foundation/NSAttributedString.h>
#import <Foundation/NSRegularExpression.h>
#import <Foundation/NSOperation.h>
#import <Foundation/NSScanner.h>
#import <Foundation/NSPredicate.h>
#import <Foundation/NSIndexSet.h>
#import <Foundation/NSOrderedSet.h>
#import <Foundation/NSByteCountFormatter.h>
#import <Foundation/NSDateComponents.h>
#import <Foundation/NSLocale.h>
#import <Foundation/NSFileCoordinator.h>
#import <Foundation/NSURLSession.h>

/* Darwin Foundation C-ABI bridge symbols exported by the Rust runtime
 * (libsystem + corefoundation crates). Declared for C/ObjC callers. */
typedef const void *CFTypeRef;
extern void CFRelease(CFTypeRef cf);
extern CFTypeRef CFRetain(CFTypeRef cf);

#endif
