#include <stdio.h>
#include <string.h>
#include <Security/Security.h>
#include <CoreFoundation/CoreFoundation.h>

static CFStringRef S(const char *s) { return CFStringCreateWithCString(NULL, s, kCFStringEncodingUTF8); }

int main(void) {
    CFMutableDictionaryRef q = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(q, kSecClass, kSecClassGenericPassword);
    CFDictionarySetValue(q, kSecAttrService, S("com.example.demo"));
    CFDictionarySetValue(q, kSecAttrAccount, S("user1"));
    SecItemDelete(q);
    CFMutableDictionaryRef add = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(add, kSecClass, kSecClassGenericPassword);
    CFDictionarySetValue(add, kSecAttrService, S("com.example.demo"));
    CFDictionarySetValue(add, kSecAttrAccount, S("user1"));
    const char *secret = "s3cr3t";
    CFDataRef d = CFDataCreate(NULL, (const UInt8*)secret, (CFIndex)strlen(secret));
    CFDictionarySetValue(add, kSecValueData, d);
    OSStatus st = SecItemAdd(add, NULL);
    printf("add=%d\n", (int)st);
    CFMutableDictionaryRef g = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(g, kSecClass, kSecClassGenericPassword);
    CFDictionarySetValue(g, kSecAttrService, S("com.example.demo"));
    CFDictionarySetValue(g, kSecAttrAccount, S("user1"));
    CFDictionarySetValue(g, kSecReturnData, kCFBooleanTrue);
    CFTypeRef res = NULL;
    OSStatus st2 = SecItemCopyMatching(g, &res);
    printf("find=%d\n", (int)st2);
    if (st2 == 0 && res) {
        CFDataRef got = (CFDataRef)res;
        const UInt8 *b = CFDataGetBytePtr(got);
        long n = CFDataGetLength(got);
        printf("secret=%.*s\n", (int)n, (const char*)b);
    }
    OSStatus st3 = SecItemDelete(q);
    printf("del=%d\n", (int)st3);
    return 0;
}
