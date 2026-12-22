#ifndef DARWULATOR_NSATTRIBUTEDSTRING_H
#define DARWULATOR_NSATTRIBUTEDSTRING_H
#import <Foundation/NSObject.h>
@class NSString;
@class NSDictionary;
@class NSData;
@interface NSTextAttachment : NSObject
- (instancetype)initWithData:(NSData *)data ofType:(NSString *)type;
- (NSData *)contentsData;
- (NSString *)fileType;
- (void)setBounds:(double)x :(double)y;
@end
@interface NSAttributedString : NSObject
- (instancetype)initWithString:(NSString *)s;
- (NSString *)string;
- (unsigned long)length;
- (NSDictionary *)attributesAtIndex:(long)i;
- (NSObject *)attribute:(NSString *)name atIndex:(long)i;
- (BOOL)containsAttachments;
@end
@interface NSMutableAttributedString : NSAttributedString
- (void)setAttributes:(NSDictionary *)attrs range:(long)location :(long)length;
- (void)addAttribute:(NSString *)name value:(NSObject *)value range:(long)location :(long)length;
- (void)appendAttributedString:(NSAttributedString *)other;
@end
#endif
