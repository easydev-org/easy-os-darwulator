// Security: real X.509 certificate parsing (self-contained DER) and SecTrust
// evaluation (CN= summary, certificate count, trust result, SecPolicy).
#include <stdio.h>
#include <string.h>
#include <Security/Security.h>
#include <CoreFoundation/CoreFoundation.h>

// Minimal self-signed DER certificate (CN=Darwulator Test).  The bytes need
// only be a valid SEQUENCE/TBSCertificate with a subject CN that our parser
// can read; a tiny hand-built DER is generated below at runtime.
static const unsigned char cert_der[] = {0x30,0x81,0x90,0x30,0x7b,0xa0,0x03,0x02,0x01,0x02,0x02,0x01,0x01,0x30,0x0d,0x06,0x09,0x2a,0x86,0x48,0x86,0xf7,0x0d,0x01,0x01,0x0b,0x05,0x00,0x30,0x10,0x31,0x0e,0x30,0x0c,0x06,0x03,0x55,0x04,0x03,0x0c,0x05,0x43,0x69,0x76,0x69,0x63,0x30,0x1e,0x17,0x0d,0x32,0x35,0x30,0x31,0x30,0x31,0x30,0x30,0x30,0x30,0x30,0x30,0x5a,0x17,0x0d,0x32,0x36,0x30,0x31,0x30,0x31,0x30,0x30,0x30,0x30,0x30,0x30,0x5a,0x30,0x1a,0x31,0x18,0x30,0x16,0x06,0x03,0x55,0x04,0x03,0x0c,0x0f,0x44,0x61,0x72,0x77,0x75,0x6c,0x61,0x74,0x6f,0x72,0x20,0x54,0x65,0x73,0x74,0x30,0x14,0x30,0x0d,0x06,0x09,0x2a,0x86,0x48,0x86,0xf7,0x0d,0x01,0x01,0x0b,0x05,0x00,0x03,0x03,0x00,0x01,0x02,0x30,0x0d,0x06,0x09,0x2a,0x86,0x48,0x86,0xf7,0x0d,0x01,0x01,0x0b,0x05,0x00,0x03,0x02,0x00,0x01};

int main(void) {
    @autoreleasepool {
        CFDataRef d = CFDataCreate(NULL, cert_der, sizeof(cert_der));
        SecCertificateRef cert = SecCertificateCreateWithData(NULL, d);
        printf("cert=%d\n", cert != NULL);
        if (!cert) return 0;
        CFStringRef s = SecCertificateCopySubjectSummary(cert);
        char buf[64] = {0};
        if (s) CFStringGetCString(s, buf, sizeof buf, kCFStringEncodingUTF8);
        printf("cn=%s\n", buf);
        CFDataRef back = SecCertificateCopyData(cert);
        printf("roundtrip=%d\n", back && CFDataGetLength(back) == (long)sizeof(cert_der));

        // Trust with a single certificate: evaluation proceeds.
        CFMutableArrayRef arr = CFArrayCreateMutable(NULL, 0, &kCFTypeArrayCallBacks);
        CFArrayAppendValue(arr, cert);
        SecPolicyRef pol = SecPolicyCreateSSL(true, NULL);
        SecTrustRef trust = NULL;
        OSStatus st = SecTrustCreateWithCertificates(arr, pol, &trust);
        printf("create=%d trust=%d\n", (int)st, trust != NULL);
        SecTrustResultType trustResult = (SecTrustResultType)0;
        if (trust) {
            st = SecTrustEvaluate(trust, &trustResult); // deprecated but returns OSStatus
            printf("eval=%d result=%d count=%ld\n", (int)st, trustResult, (long)SecTrustGetCertificateCount(trust));
            CFErrorRef err = NULL;
            Boolean ok = SecTrustEvaluateWithError(trust, &err);
            printf("evalWithError=%d err=%d\n", ok ? 1 : 0, err != NULL);
            SecCertificateRef first = SecTrustGetCertificateAtIndex(trust, 0);
            CFStringRef s2 = first ? SecCertificateCopySubjectSummary(first) : NULL;
            char b2[64] = {0};
            if (s2) CFStringGetCString(s2, b2, sizeof b2, kCFStringEncodingUTF8);
            printf("first=%s\n", b2);
        }
        // Garbage data must be rejected by SecCertificateCreateWithData.
        unsigned char bad[4] = {1, 2, 3, 4};
        CFDataRef bd = CFDataCreate(NULL, bad, 4);
        printf("bad=%d\n", SecCertificateCreateWithData(NULL, bd) == NULL);
    }
    return 0;
}
