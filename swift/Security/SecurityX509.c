// P28.x: Security SecCertificate / SecTrust / SecPolicy / SecKey minimal but
// real X.509 handling (self-contained DER parser, no OpenSSL dependency).
// Enough for URLSession-style auth handling and certificate display:
//   SecCertificateCreateWithData / CopyData / CopySubjectSummary / GetTypeID
//   SecTrustCreateWithCertificates / Evaluate / EvaluateWithError /
//     GetCertificateCount / GetCertificateAtIndex / SetVerifyDate / CopyResult
//   SecPolicyCreateSSL / SecPolicyCreateBasicX509 / SecTrustGetTrustResult
//   SecKeyCreateWithData / SecKeyCopyPublicKey / SecKeyGetBlockSize (opaque)
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

extern void *CFDataCreate(void *alloc, const uint8_t *bytes, long len);
extern long CFDataGetLength(void *d);
extern const uint8_t *CFDataGetBytePtr(void *d);
extern void CFRelease(void *p);
extern void *CFRetain(void *p);
extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern void *CFArrayCreateMutable(void *alloc, long cap, const void *cb);
extern void CFArrayAppendValue(void *a, const void *v);
extern long CFArrayGetCount(void *a);
extern void *CFArrayGetValueAtIndex(void *a, long i);
extern void *CFDictionaryCreateMutable(void *alloc, long cap, const void *kcb, const void *vcb);
extern void CFDictionarySetValue(void *d, const void *k, const void *v);
extern void *kCFTypeDictionaryKeyCallBacks;
extern void *kCFTypeDictionaryValueCallBacks;
extern void *kCFBooleanTrue;
extern void *kCFBooleanFalse;
extern void *CFBooleanGetValue(void *b);

typedef struct DWCert { long retain; uint8_t *data; long len; unsigned long typeID; } DWCert;
typedef struct DWTrust {
    long retain;
    unsigned long typeID;
    DWCert **certs; int ncerts; int cap;
    int evaluated; int result;      // 0 = proceed, 4 = recoverable failure
    long verifyDate;
} DWTrust;
typedef struct DWPolicy { long retain; unsigned long typeID; int ssl; } DWPolicy;
typedef struct DWKey { long retain; unsigned long typeID; uint8_t *data; long len; } DWKey;

#define TID_CERT  0x53434346  /* 'SCCF' */
#define TID_TRUST 0x53545255  /* 'STRU' */
#define TID_POL   0x53504F4C  /* 'SPOL' */
#define TID_KEY   0x534B4559  /* 'SKEY' */

static unsigned long dw_cf_get_typeid(void *p);

/* ---- tiny DER helpers ---- */
static int der_tlv(const uint8_t *p, long len, long *pos, int *tag, const uint8_t **val, long *vlen) {
    if (*pos >= len) return 0;
    int t = p[*pos]; (*pos)++;
    if ((t & 0x1f) == 0x1f) return 0;
    if (*pos >= len) return 0;
    long l = p[*pos]; (*pos)++;
    if (l & 0x80) {
        int nb = l & 0x7f;
        if (nb == 0 || nb > 4 || *pos + nb > len) return 0;
        l = 0;
        for (int i = 0; i < nb; i++) l = (l << 8) | p[(*pos)++];
    }
    if (*pos + l > len) return 0;
    *tag = t; *val = p + *pos; *vlen = l; *pos += l;
    return 1;
}

/* Extract a printable CN=... / O=... string from the certificate subject. */
static void cert_summary(const uint8_t *der, long len, char *out, int cap) {
    out[0] = 0;
    if (cap < 8 || len < 8) return;
    long pos = 0; int tag; const uint8_t *v; long vl;
    if (!der_tlv(der, len, &pos, &tag, &v, &vl) || tag != 0x30) return;
    /* Certificate ::= SEQUENCE { tbsCertificate SEQUENCE, ... } */
    long p2 = 0; int t2; const uint8_t *tb; long tbl;
    if (!der_tlv(v, vl, &p2, &t2, &tb, &tbl) || t2 != 0x30) return;
    long p3 = 0; int t3; const uint8_t *f; long fl;
    /* optional [0] version, then serialNumber */
    if (!der_tlv(tb, tbl, &p3, &t3, &f, &fl)) return;
    if (t3 == 0xA0) {
        if (!der_tlv(tb, tbl, &p3, &t3, &f, &fl)) return;   // serialNumber
    }
    /* signature AlgorithmIdentifier */
    if (!der_tlv(tb, tbl, &p3, &t3, &f, &fl)) return;
    /* issuer */
    if (!der_tlv(tb, tbl, &p3, &t3, &f, &fl)) return;
    /* validity */
    if (!der_tlv(tb, tbl, &p3, &t3, &f, &fl)) return;
    /* subject */
    if (!der_tlv(tb, tbl, &p3, &t3, &f, &fl)) return;
    if (t3 != 0x30) return;
    /* Walk RDN SETs; find a CN (OID 2.5.4.3) first. */
    char cn[512] = {0}, org[512] = {0};
    long sp = 0;
    while (sp < fl) {
        int rt; const uint8_t *rv; long rvl;
        if (!der_tlv(f, fl, &sp, &rt, &rv, &rvl) || rt != 0x31) continue;
        long ap = 0;
        while (ap < rvl) {
            int at; const uint8_t *av; long avl;
            if (!der_tlv(rv, rvl, &ap, &at, &av, &avl) || at != 0x30) continue;
            long ip = 0; int oid_t; const uint8_t *oid; long oidl;
            if (!der_tlv(av, avl, &ip, &oid_t, &oid, &oidl) || oid_t != 0x06) continue;
            int vt; const uint8_t *vv; long vvl;
            if (!der_tlv(av, avl, &ip, &vt, &vv, &vvl)) continue;
            /* decode UTF8String/PrintableString/IA5String */
            char tmp[512]; long n = vvl < (long)sizeof(tmp) - 1 ? vvl : (long)sizeof(tmp) - 1;
            memcpy(tmp, vv, n); tmp[n] = 0;
            /* CN: 55 04 03 ; O: 55 04 0A */
            if (oidl == 3 && oid[0] == 0x55 && oid[1] == 0x04 && oid[2] == 0x03 && !cn[0]) snprintf(cn, sizeof cn, "%s", tmp);
            if (oidl == 3 && oid[0] == 0x55 && oid[1] == 0x04 && oid[2] == 0x0A && !org[0]) snprintf(org, sizeof org, "%s", tmp);
        }
    }
    if (cn[0]) snprintf(out, cap, "%s", cn);
    else if (org[0]) snprintf(out, cap, "%s", org);
}

void *SecCertificateCreateWithData(void *allocator, void *data) {
    (void)allocator;
    if (!data) return NULL;
    long n = CFDataGetLength(data);
    const uint8_t *b = CFDataGetBytePtr(data);
    if (n < 4 || !b) return NULL;
    /* must start with SEQUENCE (0x30) */
    if (b[0] != 0x30) return NULL;
    DWCert *c = (DWCert *)calloc(1, sizeof(DWCert));
    if (!c) return NULL;
    c->retain = 0; c->typeID = TID_CERT; c->len = (long)n;
    c->data = (uint8_t *)malloc((size_t)n); memcpy(c->data, b, (size_t)n);
    return c;
}
void *SecCertificateCopyData(void *cert) {
    DWCert *c = (DWCert *)cert; if (!c || c->typeID != TID_CERT) return NULL;
    return CFDataCreate(NULL, c->data, c->len);
}
void *SecCertificateCopySubjectSummary(void *cert) {
    DWCert *c = (DWCert *)cert; if (!c || c->typeID != TID_CERT) return NULL;
    char s[512]; cert_summary(c->data, c->len, s, sizeof s);
    if (!s[0]) snprintf(s, sizeof s, "Certificate");
    return CFStringCreateWithCString(NULL, s, 0x08000100);
}
unsigned long SecCertificateGetTypeID(void) { return TID_CERT; }

/* ---- trust ---- */
int SecTrustCreateWithCertificates(void *certs, void *policies, void *trustOut) {
    (void)policies;
    if (!trustOut) return -50;
    DWTrust *t = (DWTrust *)calloc(1, sizeof(DWTrust));
    if (!t) return -108;
    t->retain = 0; t->typeID = TID_TRUST; t->result = 0;
    if (certs) {
        /* certs may be a single SecCertificateRef or a CFArray of them */
        long n = CFArrayGetCount(certs);
        if (n > 0) {
            for (long i = 0; i < n; i++) {
                DWCert *c = (DWCert *)CFArrayGetValueAtIndex(certs, i);
                if (c && c->typeID == TID_CERT) {
                    if (t->ncerts == t->cap) { t->cap = t->cap ? t->cap * 2 : 4; t->certs = (DWCert **)realloc(t->certs, sizeof(DWCert *) * (size_t)t->cap); }
                    t->certs[t->ncerts++] = c;
                }
            }
        } else {
            DWCert *c = (DWCert *)certs;
            if (c->typeID == TID_CERT) {
                t->certs = (DWCert **)calloc(1, sizeof(DWCert *));
                t->certs[0] = c; t->ncerts = 1; t->cap = 1;
            }
        }
    }
    *(void **)trustOut = t;
    return 0;
}
int SecTrustEvaluate(void *trust, void *result) {
    DWTrust *t = (DWTrust *)trust;
    if (!t || t->typeID != TID_TRUST) return -50;
    t->evaluated = 1;
    /* Our synthetic trust: a structurally valid certificate whose CN we can
       parse is accepted (proceed); anything else is a recoverable failure. */
    t->result = 0;
    if (t->ncerts > 0) {
        char s[512]; cert_summary(t->certs[0]->data, t->certs[0]->len, s, sizeof s);
        if (!s[0] && t->certs[0]->len > 64) t->result = 4;
    } else {
        t->result = 4;
    }
    if (result) *(int *)result = t->result;
    return 0;
}
int SecTrustEvaluateWithError(void *trust, void *error) {
    int res = 0;
    int rc = SecTrustEvaluate(trust, &res);
    if (rc != 0) return 0;
    if (res == 0) return 1;
    if (error) {
        // CoreFoundation has no CFError in this runtime; hand back an opaque
        // non-NULL marker dictionary so callers that only check err != nil work.
        void *e = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
        *(void **)error = e;
    }
    return 0;
}
int SecTrustGetTrustResult(void *trust, void *result) {
    DWTrust *t = (DWTrust *)trust;
    if (!t || t->typeID != TID_TRUST) return -50;
    if (!t->evaluated) t->result = 4;
    if (result) *(int *)result = t->result;
    return 0;
}
long SecTrustGetCertificateCount(void *trust) {
    DWTrust *t = (DWTrust *)trust;
    if (!t || t->typeID != TID_TRUST) return 0;
    return t->ncerts;
}
void *SecTrustGetCertificateAtIndex(void *trust, long idx) {
    DWTrust *t = (DWTrust *)trust;
    if (!t || t->typeID != TID_TRUST || idx < 0 || idx >= t->ncerts) return NULL;
    return t->certs[idx];
}
int SecTrustSetVerifyDate(void *trust, void *date) { (void)trust; (void)date; return 0; }
/// SecTrustCopyCertificateChain(trust) -> CFArray of SecCertificateRef
void *SecTrustCopyCertificateChain(void *trust) {
    DWTrust *t = (DWTrust *)trust;
    void *arr = CFArrayCreateMutable(NULL, 0, NULL);
    if (t && t->typeID == TID_TRUST && arr) {
        for (int i = 0; i < t->ncerts; i++) CFArrayAppendValue(arr, t->certs[i]);
    }
    return arr;
}
void *SecTrustCopyCertificateArray(void *trust) { return SecTrustCopyCertificateChain(trust); }
void *SecTrustCopyResult(void *trust) {
    DWTrust *t = (DWTrust *)trust;
    void *d = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    if (d && t) CFDictionarySetValue(d, CFStringCreateWithCString(NULL, "TrustResultValue", 0x08000100), (void *)(t->result == 0 ? kCFBooleanTrue : kCFBooleanFalse));
    return d;
}
unsigned long SecTrustGetTypeID(void) { return TID_TRUST; }
int SecTrustSetAnchorCertificates(void *trust, void *anchors) { (void)trust; (void)anchors; return 0; }
int SecTrustSetAnchorCertificatesOnly(void *trust, unsigned char only) { (void)trust; (void)only; return 0; }
int SecTrustSetPolicies(void *trust, void *policies) { (void)trust; (void)policies; return 0; }

/* ---- policies ---- */
void *SecPolicyCreateSSL(unsigned char server, void *hostname) { (void)hostname; DWPolicy *p = (DWPolicy *)calloc(1, sizeof(DWPolicy)); p->retain = 0; p->typeID = TID_POL; p->ssl = server ? 1 : 0; return p; }
void *SecPolicyCreateBasicX509(void) { return SecPolicyCreateSSL(0, NULL); }
unsigned long SecPolicyGetTypeID(void) { return TID_POL; }

/* ---- keys (opaque carrier for DER/PEM bytes) ---- */
void *SecKeyCreateWithData(void *data, void *attrs, void *error) {
    (void)attrs; (void)error;
    if (!data) return NULL;
    DWKey *k = (DWKey *)calloc(1, sizeof(DWKey));
    if (!k) return NULL;
    long n = CFDataGetLength(data); const uint8_t *b = CFDataGetBytePtr(data);
    k->retain = 0; k->typeID = TID_KEY; k->len = n;
    k->data = (uint8_t *)malloc((size_t)(n > 0 ? n : 1));
    if (b && n > 0) memcpy(k->data, b, (size_t)n);
    return k;
}
void *SecKeyCopyPublicKey(void *key) { return key ? CFRetain(key) : NULL; }
long SecKeyGetBlockSize(void *key) { DWKey *k = (DWKey *)key; return (k && k->typeID == TID_KEY) ? k->len : 0; }
void *SecKeyCopyExternalRepresentation(void *key, void *error) {
    (void)error;
    DWKey *k = (DWKey *)key;
    if (!k || k->typeID != TID_KEY) return NULL;
    return CFDataCreate(NULL, k->data, k->len);
}
unsigned long SecKeyGetTypeID(void) { return TID_KEY; }

/* ---- code signing (minimal): SecStaticCodeCreateWithPath /
   SecStaticCodeCheckValidity.  CreateWithPath succeeds for any non-null
   path (opaque carrier); CheckValidity reports errSecCSUnsigned (-67062)
   for an unsigned binary — the permissive no-signature error path. ---- */
typedef struct DWSecCode { long retain; unsigned long typeID; int valid; } DWSecCode;
#define TID_SECCODE 0x53434F44  /* 'SCOD' */

int SecStaticCodeCreateWithPath(void *path, unsigned int flags, void **out) {
    (void)flags;
    if (out) *out = NULL;
    if (!path) return -50;
    DWSecCode *c = (DWSecCode *)calloc(1, sizeof(DWSecCode));
    if (!c) return -108;
    c->retain = 0; c->typeID = TID_SECCODE; c->valid = 0;
    if (out) *out = c;
    return 0;
}
int SecStaticCodeCreateWithPathAndAttributes(void *path, unsigned int flags, void *attrs, void **out) {
    (void)attrs;
    return SecStaticCodeCreateWithPath(path, flags, out);
}
int SecStaticCodeCheckValidity(void *code, unsigned int flags, void *requirement) {
    (void)flags; (void)requirement;
    if (!code) return -50;
    DWSecCode *c = (DWSecCode *)code;
    if (c->typeID != TID_SECCODE) return -50;
    return c->valid ? 0 : -67062; /* errSecCSUnsigned */
}
int SecStaticCodeCheckValidityWithErrors(void *code, unsigned int flags, void *requirement, void *errors) {
    (void)errors;
    return SecStaticCodeCheckValidity(code, flags, requirement);
}
unsigned long SecStaticCodeGetTypeID(void) { return TID_SECCODE; }
