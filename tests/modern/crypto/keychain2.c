// P3.3 crypto gate: Keychain persists to the user directory
// ($HOME/Library/Application Support/darwulator-keychain) across processes,
// honours DW_KEYCHAIN_PATH, and returns CFArray for match-all queries.
#include <stdio.h>
#include <string.h>
#include <Security/Security.h>
#include <CoreFoundation/CoreFoundation.h>
static CFStringRef S(const char *s) { return CFStringCreateWithCString(NULL, s, kCFStringEncodingUTF8); }
static CFMutableDictionaryRef base(void) {
    CFMutableDictionaryRef q = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    CFDictionarySetValue(q, kSecClass, kSecClassGenericPassword);
    CFDictionarySetValue(q, kSecAttrService, S("com.example.kc2"));
    CFDictionarySetValue(q, kSecAttrAccount, S("u"));
    return q;
}
int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "--read") == 0) {
        CFMutableDictionaryRef q = base();
        CFDictionarySetValue(q, kSecReturnData, kCFBooleanTrue);
        CFTypeRef res = NULL;
        OSStatus st = SecItemCopyMatching(q, &res);
        char got[64] = {0};
        if (st == 0 && res) {
            CFDataRef d = (CFDataRef)res; long n = CFDataGetLength(d); if (n > 63) n = 63;
            memcpy(got, CFDataGetBytePtr(d), (size_t)n);
        }
        printf("kc2read=%d secret=%s\n", (int)st, got);
        return 0;
    }
    CFMutableDictionaryRef q = base();
    SecItemDelete(q);
    CFMutableDictionaryRef add = base();
    CFDictionarySetValue(add, kSecValueData, CFDataCreate(NULL, (const UInt8 *)"persisted", 9));
    OSStatus st = SecItemAdd(add, NULL);
    printf("kc2=add=%d\n", (int)st);
    // match-all query returns a CFArray of CFData (real CFArray helpers)
    CFMutableDictionaryRef all = base();
    CFDictionarySetValue(all, kSecReturnData, kCFBooleanTrue);
    CFDictionarySetValue(all, kSecMatchLimit, kSecMatchLimitAll);
    CFTypeRef res = NULL;
    OSStatus st2 = SecItemCopyMatching(all, &res);
    int count = 0;
    char got[64] = {0};
    if (st2 == 0 && res && CFGetTypeID(res) == CFArrayGetTypeID()) {
        count = (int)CFArrayGetCount(res);
        if (count > 0) {
            CFDataRef d = (CFDataRef)CFArrayGetValueAtIndex(res, 0);
            long n = CFDataGetLength(d); if (n > 63) n = 63;
            memcpy(got, CFDataGetBytePtr(d), (size_t)n);
        }
    }
    printf("kc2=all=%d count=%d secret=%s\n", (int)st2, count, got);
    // second process: just read (run.sh calls with --read to verify persistence)
    return 0;
}
