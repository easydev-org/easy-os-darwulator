// P3.3 crypto gate: Security framework — Keychain SecItem round trip
// (add / copy / update / delete), X.509 certificate parse + SecTrust
// evaluation (CN summary, cert count, trust result), and opaque SecKey
// carrier (create from data, external representation round trip, block size).
#include <stdio.h>
#include <string.h>
#include <Security/Security.h>
#include <CoreFoundation/CoreFoundation.h>

static CFStringRef S(const char *s) { return CFStringCreateWithCString(NULL, s, kCFStringEncodingUTF8); }
// deprecated-but-still-available RSA padding helpers (declared in SecKey.h only
// inside SEC_OS_IPHONE / deprecated sections of the 26 SDK headers)
int SecKeyEncrypt(void *key, unsigned int padding, const uint8_t *plainText, size_t plainTextLen, uint8_t *cipherText, size_t *cipherTextLen);
int SecKeyDecrypt(void *key, unsigned int padding, const uint8_t *cipherText, size_t cipherTextLen, uint8_t *plainText, size_t *plainTextLen);

// Self-signed DER certificate with subject CN=Darwulator Test (same shape as
// the tier2 trust client).
static const unsigned char cert_der[] = {0x30,0x81,0x90,0x30,0x7b,0xa0,0x03,0x02,0x01,0x02,0x02,0x01,0x01,0x30,0x0d,0x06,0x09,0x2a,0x86,0x48,0x86,0xf7,0x0d,0x01,0x01,0x0b,0x05,0x00,0x30,0x10,0x31,0x0e,0x30,0x0c,0x06,0x03,0x55,0x04,0x03,0x0c,0x05,0x43,0x69,0x76,0x69,0x63,0x30,0x1e,0x17,0x0d,0x32,0x35,0x30,0x31,0x30,0x31,0x30,0x30,0x30,0x30,0x30,0x30,0x5a,0x17,0x0d,0x32,0x36,0x30,0x31,0x30,0x31,0x30,0x30,0x30,0x30,0x30,0x30,0x5a,0x30,0x1a,0x31,0x18,0x30,0x16,0x06,0x03,0x55,0x04,0x03,0x0c,0x0f,0x44,0x61,0x72,0x77,0x75,0x6c,0x61,0x74,0x6f,0x72,0x20,0x54,0x65,0x73,0x74,0x30,0x14,0x30,0x0d,0x06,0x09,0x2a,0x86,0x48,0x86,0xf7,0x0d,0x01,0x01,0x0b,0x05,0x00,0x03,0x03,0x00,0x01,0x02,0x30,0x0d,0x06,0x09,0x2a,0x86,0x48,0x86,0xf7,0x0d,0x01,0x01,0x0b,0x05,0x00,0x03,0x02,0x00,0x01};

int main(void) {
        // ---- 1) Keychain: add / find / update / delete ----
        CFMutableDictionaryRef q = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(q, kSecClass, kSecClassGenericPassword);
        CFDictionarySetValue(q, kSecAttrService, S("com.example.modern"));
        CFDictionarySetValue(q, kSecAttrAccount, S("user1"));
        SecItemDelete(q);
        CFMutableDictionaryRef add = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(add, kSecClass, kSecClassGenericPassword);
        CFDictionarySetValue(add, kSecAttrService, S("com.example.modern"));
        CFDictionarySetValue(add, kSecAttrAccount, S("user1"));
        const char *secret = "s3cr3t";
        CFDictionarySetValue(add, kSecValueData, CFDataCreate(NULL, (const UInt8 *)secret, (CFIndex)strlen(secret)));
        OSStatus st = SecItemAdd(add, NULL);
        printf("keychain=add=%d\n", (int)st);

        CFMutableDictionaryRef g = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(g, kSecClass, kSecClassGenericPassword);
        CFDictionarySetValue(g, kSecAttrService, S("com.example.modern"));
        CFDictionarySetValue(g, kSecAttrAccount, S("user1"));
        CFDictionarySetValue(g, kSecReturnData, kCFBooleanTrue);
        CFTypeRef res = NULL;
        OSStatus st2 = SecItemCopyMatching(g, &res);
        char got[64] = {0};
        if (st2 == 0 && res) {
            CFDataRef d = (CFDataRef)res;
            long n = CFDataGetLength(d);
            if (n > 63) n = 63;
            memcpy(got, CFDataGetBytePtr(d), (size_t)n);
        }
        printf("keychain=find=%d secret=%s\n", (int)st2, got);

        // update the secret, then read back
        CFMutableDictionaryRef upd = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        const char *secret2 = "n3w-s3cr3t";
        CFDictionarySetValue(upd, kSecValueData, CFDataCreate(NULL, (const UInt8 *)secret2, (CFIndex)strlen(secret2)));
        OSStatus st3 = SecItemUpdate(q, upd);
        res = NULL;
        OSStatus st4 = SecItemCopyMatching(g, &res);
        memset(got, 0, sizeof got);
        if (st4 == 0 && res) {
            CFDataRef d = (CFDataRef)res;
            long n = CFDataGetLength(d);
            if (n > 63) n = 63;
            memcpy(got, CFDataGetBytePtr(d), (size_t)n);
        }
        printf("keychain=update=%d reread=%d secret=%s\n", (int)st3, (int)st4, got);

        OSStatus st5 = SecItemDelete(q);
        OSStatus st6 = SecItemCopyMatching(g, &res);
        printf("keychain=delete=%d gone=%d\n", (int)st5, (int)(st6 == -25300));

        // ---- 2) X.509 certificate + SecTrust ----
        CFDataRef cd = CFDataCreate(NULL, cert_der, sizeof(cert_der));
        SecCertificateRef cert = SecCertificateCreateWithData(NULL, cd);
        char cn[64] = {0};
        if (cert) {
            CFStringRef s = SecCertificateCopySubjectSummary(cert);
            if (s) CFStringGetCString(s, cn, sizeof cn, kCFStringEncodingUTF8);
        }
        printf("cert=parsed=%d cn=%s\n", cert != NULL, cn);

        CFMutableArrayRef arr = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
        CFArrayAppendValue(arr, cert);
        SecPolicyRef pol = SecPolicyCreateSSL(true, NULL);
        SecTrustRef trust = NULL;
        OSStatus ts = SecTrustCreateWithCertificates(arr, pol, &trust);
        SecTrustResultType tr = (SecTrustResultType)0;
        OSStatus es = trust ? SecTrustEvaluate(trust, &tr) : -1;
        printf("trust=create=%d eval=%d result=%d count=%ld\n",
               (int)ts, (int)es, (int)tr, trust ? (long)SecTrustGetCertificateCount(trust) : -1L);
        CFDataRef bad = CFDataCreate(NULL, (const UInt8 *)"\x01\x02\x03\x04", 4);
        printf("cert=rejectBad=%d\n", SecCertificateCreateWithData(NULL, bad) == NULL);

        // ---- 3) opaque SecKey carrier: data -> key -> external repr ----
        const unsigned char rawkey[32] = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32};
        CFDataRef kd = CFDataCreate(NULL, rawkey, sizeof(rawkey));
        SecKeyRef key = SecKeyCreateWithData(kd, NULL, NULL);
        CFDataRef ext = key ? SecKeyCopyExternalRepresentation(key, NULL) : NULL;
        int same = ext && CFDataGetLength(ext) == (long)sizeof(rawkey) &&
                   memcmp(CFDataGetBytePtr(ext), rawkey, sizeof(rawkey)) == 0;
        printf("key=created=%d blockSize=%ld roundtrip=%d\n",
               key != NULL, key ? (long)SecKeyGetBlockSize(key) : -1L, same);

        // ---- 4) SecKey real crypto via OpenSSL (keygen/sign/verify/encrypt) ----
        CFMutableDictionaryRef ecAttrs = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(ecAttrs, kSecAttrKeyType, kSecAttrKeyTypeECSECPrimeRandom);
        int ecBits = 256;
        CFDictionarySetValue(ecAttrs, kSecAttrKeySizeInBits, CFNumberCreate(NULL, kCFNumberIntType, &ecBits));
        SecKeyRef ecKey = SecKeyCreateRandomKey(ecAttrs, NULL);
        SecKeyRef ecPub = ecKey ? SecKeyCopyPublicKey(ecKey) : NULL;
        CFDataRef msg = CFDataCreate(NULL, (const UInt8 *)"hello darwulator", 16);
        CFDataRef tampered = CFDataCreate(NULL, (const UInt8 *)"hello darwulatoX", 16);
        CFDataRef ecSig = ecKey ? SecKeyCreateSignature(ecKey, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, msg, NULL) : NULL;
        unsigned char ecOk = (ecKey && ecPub && ecSig) ? SecKeyVerifySignature(ecPub, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, msg, ecSig, NULL) : 0;
        unsigned char ecBad = (ecKey && ecPub && ecSig) ? SecKeyVerifySignature(ecPub, kSecKeyAlgorithmECDSASignatureMessageX962SHA256, tampered, ecSig, NULL) : 1;
        printf("ec=keygen=%d pub=%d sign=%d verify=%d tamper=%d sigok=%d\n",
               ecKey != NULL, ecPub != NULL, ecSig != NULL, (int)ecOk, (int)ecBad,
               (ecSig && CFDataGetLength(ecSig) >= 64 && CFDataGetLength(ecSig) <= 80) ? 1 : 0);

        CFMutableDictionaryRef rsaAttrs = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        CFDictionarySetValue(rsaAttrs, kSecAttrKeyType, kSecAttrKeyTypeRSA);
        int rsaBits = 2048;
        CFDictionarySetValue(rsaAttrs, kSecAttrKeySizeInBits, CFNumberCreate(NULL, kCFNumberIntType, &rsaBits));
        SecKeyRef rsaKey = SecKeyCreateRandomKey(rsaAttrs, NULL);
        SecKeyRef rsaPub = rsaKey ? SecKeyCopyPublicKey(rsaKey) : NULL;
        CFDataRef rsaSig = rsaKey ? SecKeyCreateSignature(rsaKey, kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA256, msg, NULL) : NULL;
        unsigned char rsaOk = (rsaKey && rsaPub && rsaSig) ? SecKeyVerifySignature(rsaPub, kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA256, msg, rsaSig, NULL) : 0;
        unsigned char rsaBad = (rsaKey && rsaPub && rsaSig) ? SecKeyVerifySignature(rsaPub, kSecKeyAlgorithmRSASignatureMessagePKCS1v15SHA256, tampered, rsaSig, NULL) : 1;
        unsigned char ct[512]; size_t ctl = sizeof ct;
        int encOk = (rsaPub && SecKeyEncrypt(rsaPub, kSecPaddingPKCS1, (const UInt8 *)"secret message", 14, ct, &ctl) == 0) ? 1 : 0;
        unsigned char pt[512]; size_t ptl = sizeof pt;
        int decOk = encOk && SecKeyDecrypt(rsaKey, kSecPaddingPKCS1, ct, ctl, pt, &ptl) == 0 ? 1 : 0;
        int decMatch = decOk && ptl == 14 && memcmp(pt, "secret message", 14) == 0;
        printf("rsa=keygen=%d pub=%d sign=%d verify=%d tamper=%d siglen=%ld blocksize=%ld enc=%d dec=%d match=%d\n",
               rsaKey != NULL, rsaPub != NULL, rsaSig != NULL, (int)rsaOk, (int)rsaBad,
               rsaSig ? (long)CFDataGetLength(rsaSig) : -1L,
               rsaKey ? (long)SecKeyGetBlockSize(rsaKey) : -1L, encOk, decOk, decMatch);
        printf("CRYPTO_PROBE_DONE\n");
    return 0;
}
