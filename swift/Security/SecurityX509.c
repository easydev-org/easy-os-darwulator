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

extern void *dw_host_dlopen(const char *name, int flags);
extern void *dw_host_dlsym(void *handle, const char *name);

extern void *CFDataCreate(void *alloc, const uint8_t *bytes, long len);
extern long CFDataGetLength(void *d);
extern const uint8_t *CFDataGetBytePtr(void *d);
extern void CFRelease(void *p);
extern void *CFRetain(void *p);
extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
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

extern void *kSecAttrKeyType;
extern void *kSecAttrKeySizeInBits;
extern void *kSecAttrKeyClass;
extern void *kSecAttrKeyClassPrivate;
extern void *kSecAttrKeyClassPublic;
static void *dw_crypto(void);
static uint8_t *pem_decode(const char *pem, long *outLen);
static char *pem_encode(const char *label, const uint8_t *der, long len);

typedef struct DWCert { long retain; uint8_t *data; long len; unsigned long typeID; } DWCert;
typedef struct DWTrust {
    long retain;
    unsigned long typeID;
    DWCert **certs; int ncerts; int cap;
    int evaluated; int result;      // 0 = proceed, 4 = recoverable failure
    long verifyDate;
    DWCert **anchors; int nanchors; int anchcap;  // explicit anchor certs
    int ssl;                         // 1 when created with SecPolicyCreateSSL
    char hostname[256];              // expected hostname (empty = skip)
} DWTrust;
typedef struct DWPolicy { long retain; unsigned long typeID; int ssl; char hostname[256]; } DWPolicy;
typedef struct DWKey {
    long retain; unsigned long typeID; uint8_t *data; long len;
    int kind;      // 0 = raw/opaque, 1 = RSA, 2 = EC P-256
    int isPublic;  // 1 = public key (SecKeyCopyPublicKey / generated public half)
    int bits;      // key size in bits
} DWKey;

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
    if (!trustOut) return -50;
    DWTrust *t = (DWTrust *)calloc(1, sizeof(DWTrust));
    if (!t) return -108;
    t->retain = 0; t->typeID = TID_TRUST; t->result = 0;
    /* policies may be a single SecPolicyRef or a CFArray of them. */
    if (policies) {
        DWPolicy *pol = NULL;
        long pn = CFArrayGetCount(policies);
        if (pn > 0) pol = (DWPolicy *)CFArrayGetValueAtIndex(policies, 0);
        else if (((long *)policies)[1] == TID_POL) pol = (DWPolicy *)policies;
        if (pol && pol->typeID == TID_POL) {
            t->ssl = pol->ssl;
            if (pol->hostname[0]) snprintf(t->hostname, sizeof(t->hostname), "%s", pol->hostname);
        }
    }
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
/* ---- X.509 chain verification via the host OpenSSL (libcrypto.so.3) ----
 * Openssl 1.1/3.0 X509_STORE_CTX API: d2i_X509 / X509_STORE_new /
 * X509_STORE_add_cert / X509_STORE_CTX_init / X509_verify_cert (which also
 * checks validity dates and, for SSL policies, the hostname against
 * X509_VERIFY_PARAM_set1_host).  If libcrypto is unavailable, fall back to the
 * structural heuristic used before. */
int dw_openssl_verify_chain(const uint8_t *leaf, long leaflen,
                            uint8_t **chain, long *chainlens, int nchain,
                            uint8_t **anchors, long *anchorlens, int nanchors,
                            const char *hostname) {
    void *lib = dw_crypto(); if (!lib) return -1;
    void *(*d2i_X509)(void **, const unsigned char **, long) = dw_host_dlsym(lib, "d2i_X509");
    void (*X509_free)(void *) = dw_host_dlsym(lib, "X509_free");
    void *(*X509_STORE_new)(void) = dw_host_dlsym(lib, "X509_STORE_new");
    int (*X509_STORE_add_cert)(void *, void *) = dw_host_dlsym(lib, "X509_STORE_add_cert");
    void (*X509_STORE_free)(void *) = dw_host_dlsym(lib, "X509_STORE_free");
    void *(*X509_STORE_CTX_new)(void) = dw_host_dlsym(lib, "X509_STORE_CTX_new");
    int (*X509_STORE_CTX_init)(void *, void *, void *, void *) = dw_host_dlsym(lib, "X509_STORE_CTX_init");
    int (*X509_verify_cert)(void *) = dw_host_dlsym(lib, "X509_verify_cert");
    void (*X509_STORE_CTX_free)(void *) = dw_host_dlsym(lib, "X509_STORE_CTX_free");
    void *(*OPENSSL_sk_new_null)(void) = dw_host_dlsym(lib, "OPENSSL_sk_new_null");
    int (*OPENSSL_sk_push)(void *, const void *) = dw_host_dlsym(lib, "OPENSSL_sk_push");
    void (*OPENSSL_sk_free)(void *) = dw_host_dlsym(lib, "OPENSSL_sk_free");
    void *(*X509_STORE_CTX_get0_param)(void *) = dw_host_dlsym(lib, "X509_STORE_CTX_get0_param");
    int (*X509_VERIFY_PARAM_set1_host)(void *, const char *, size_t) = dw_host_dlsym(lib, "X509_VERIFY_PARAM_set1_host");
    if (!d2i_X509 || !X509_STORE_new || !X509_STORE_add_cert || !X509_STORE_CTX_new || !X509_STORE_CTX_init || !X509_verify_cert) return -1;
    const unsigned char *p = leaf;
    void *leaf_x = d2i_X509(NULL, &p, leaflen);
    if (!leaf_x) return 1; /* invalid DER -> failure */
    void *store = X509_STORE_new();
    if (!store) { if (X509_free) X509_free(leaf_x); return -1; }
    int added = 0;
    for (int i = 0; i < nanchors; i++) {
        const unsigned char *ap = anchors[i];
        void *ax = d2i_X509(NULL, &ap, anchorlens[i]);
        if (ax) { X509_STORE_add_cert(store, ax); added++; /* store owns a ref? add_cert increments ref in OpenSSL 3 */ if (X509_free) X509_free(ax); }
    }
    if (added == 0) { /* no explicit anchors: fall back to the system trust store if loadable */
        int (*load)(void *, const char *, const char *) = dw_host_dlsym(lib, "X509_STORE_load_locations");
        if (load) load(store, "/etc/ssl/certs/ca-certificates.crt", NULL);
    }
    void *sk = OPENSSL_sk_new_null ? OPENSSL_sk_new_null() : NULL;
    for (int i = 0; i < nchain; i++) {
        const unsigned char *cp = chain[i];
        void *cx = d2i_X509(NULL, &cp, chainlens[i]);
        if (cx) { if (sk) OPENSSL_sk_push(sk, cx); if (i > 0 && X509_free) X509_free(cx); }
    }
    void *ctx = X509_STORE_CTX_new();
    int ok = 0;
    if (ctx && X509_STORE_CTX_init(ctx, store, leaf_x, sk) == 1) {
        if (hostname && hostname[0] && X509_STORE_CTX_get0_param && X509_VERIFY_PARAM_set1_host) {
            X509_VERIFY_PARAM_set1_host(X509_STORE_CTX_get0_param(ctx), hostname, 0);
        }
        ok = X509_verify_cert(ctx) == 1 ? 0 : 1;
    } else ok = 1;
    if (ctx && X509_STORE_CTX_free) X509_STORE_CTX_free(ctx);
    if (sk) {
        if (OPENSSL_sk_free) OPENSSL_sk_free(sk);
    }
    if (X509_STORE_free) X509_STORE_free(store);
    if (X509_free) X509_free(leaf_x);
    (void)chainlens; (void)anchorlens;
    return ok;
}

int SecTrustEvaluate(void *trust, void *result) {
    DWTrust *t = (DWTrust *)trust;
    if (!t || t->typeID != TID_TRUST) return -50;
    t->evaluated = 1;
    t->result = 0;
    if (t->ncerts <= 0) { t->result = 4; if (result) *(int *)result = t->result; return 0; }
    /* chain: leaf first, then any intermediates (certs[1..]). */
    uint8_t *chain[16]; long chainlen[16]; int nchain = 0;
    for (int i = 0; i < t->ncerts && nchain < 16; i++) { chain[nchain] = t->certs[i]->data; chainlen[nchain] = t->certs[i]->len; nchain++; }
    uint8_t *anchors[16]; long anchorlen[16]; int nanchors = 0;
    for (int i = 0; i < t->nanchors && nanchors < 16; i++) { anchors[nanchors] = t->anchors[i]->data; anchorlen[nanchors] = t->anchors[i]->len; nanchors++; }
    int r;
    if (nanchors == 0) {
        /* No explicit anchors: accept self-signed roots present in the chain
           (i.e. verify with the last chain cert as its own anchor). */
        anchors[0] = chain[nchain - 1]; anchorlen[0] = chainlen[nchain - 1]; nanchors = 1;
    }
    const char *host = (t->ssl && t->hostname[0] && strcmp(t->hostname, "*") != 0) ? t->hostname : NULL;
    r = dw_openssl_verify_chain(chain[0], chainlen[0], chain, chainlen, nchain,
                                anchors, anchorlen, nanchors, host);
    if (r < 0) {
        /* libcrypto unavailable: old structural heuristic. */
        char s[512]; cert_summary(t->certs[0]->data, t->certs[0]->len, s, sizeof s);
        t->result = (!s[0] && t->certs[0]->len > 64) ? 4 : 0;
    } else {
        t->result = r == 0 ? 0 : 4;   /* 0 = proceed, 4 = recoverable failure */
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
int SecTrustSetAnchorCertificates(void *trust, void *anchors) {
    DWTrust *t = (DWTrust *)trust;
    if (!t || t->typeID != TID_TRUST) return -50;
    t->nanchors = 0;
    if (!anchors) return 0;
    long n = CFArrayGetCount(anchors);
    for (long i = 0; i < n; i++) {
        DWCert *c = (DWCert *)CFArrayGetValueAtIndex(anchors, i);
        if (c && c->typeID == TID_CERT) {
            if (t->nanchors == t->anchcap) { t->anchcap = t->anchcap ? t->anchcap * 2 : 4; t->anchors = (DWCert **)realloc(t->anchors, sizeof(DWCert *) * (size_t)t->anchcap); }
            t->anchors[t->nanchors++] = c;
        }
    }
    return 0;
}
int SecTrustSetAnchorCertificatesOnly(void *trust, unsigned char only) { (void)trust; (void)only; return 0; }
int SecTrustSetPolicies(void *trust, void *policies) { (void)trust; (void)policies; return 0; }

/* ---- policies ---- */
void *SecPolicyCreateSSL(unsigned char server, void *hostname) {
    DWPolicy *p = (DWPolicy *)calloc(1, sizeof(DWPolicy));
    p->retain = 0; p->typeID = TID_POL; p->ssl = server ? 1 : 0;
    if (hostname) {
        char buf[256] = {0};
        if (CFStringGetCString(hostname, buf, sizeof buf, 0x08000100)) snprintf(p->hostname, sizeof(p->hostname), "%s", buf);
    }
    return p;
}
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
long SecKeyGetBlockSize(void *key) {
    DWKey *k = (DWKey *)key;
    if (!k || k->typeID != TID_KEY) return 0;
    /* RSA / EC: modulus (or field) size in bytes; opaque carrier: data length. */
    if (k->kind == 1 || k->kind == 2) return k->bits > 0 ? (long)((k->bits + 7) / 8) : k->len;
    return k->len;
}
void *SecKeyCopyExternalRepresentation(void *key, void *error) {
    (void)error;
    DWKey *k = (DWKey *)key;
    if (!k || k->typeID != TID_KEY) return NULL;
    return CFDataCreate(NULL, k->data, k->len);
}
unsigned long SecKeyGetTypeID(void) { return TID_KEY; }

/* Load a DWKey into an OpenSSL EVP_PKEY (private or public PEM in k->data). */
typedef struct { void *pkey; } DWLoadedKey;
static void *dw_load_pkey(DWKey *k) {
    void *lib = dw_crypto(); if (!lib) return NULL;
    void *(*BIO_new_mem_buf)(const void *, int) = dw_host_dlsym(lib, "BIO_new_mem_buf");
    void *(*PEM_read_bio_PrivateKey)(void *, void **, void *, void *) = dw_host_dlsym(lib, "PEM_read_bio_PrivateKey");
    void *(*PEM_read_bio_PUBKEY)(void *, void **, void *, void *) = dw_host_dlsym(lib, "PEM_read_bio_PUBKEY");
    if (!BIO_new_mem_buf) return NULL;
    char *pem = pem_encode(k->isPublic ? "PUBLIC KEY" : "PRIVATE KEY", k->data, k->len);
    if (!pem) return NULL;
    void *bio = BIO_new_mem_buf(pem, -1);
    void *pk = NULL;
    if (bio) {
        if (k->isPublic) { if (PEM_read_bio_PUBKEY) pk = PEM_read_bio_PUBKEY(bio, NULL, NULL, NULL); }
        else { if (PEM_read_bio_PrivateKey) pk = PEM_read_bio_PrivateKey(bio, NULL, NULL, NULL); }
    }
    free(pem);
    return pk;
}

/* SecKeyCopyPublicKey: derive the SPKI PEM from the private key via OpenSSL
 * and return a public DWKey (the opaque carrier keeps PEM text in data). */
void *SecKeyCopyPublicKey(void *key) {
    DWKey *k = (DWKey *)key;
    if (!k || k->typeID != TID_KEY) return NULL;
    if (k->isPublic) return CFRetain(key);
    if (k->kind == 0) return CFRetain(key);
    void *lib = dw_crypto(); if (!lib) return CFRetain(key);
    void *pk = dw_load_pkey(k);
    if (!pk) return CFRetain(key);
    void *(*BIO_new)(void *) = dw_host_dlsym(lib, "BIO_new");
    void *(*BIO_s_mem)(void) = dw_host_dlsym(lib, "BIO_s_mem");
    int (*PEM_write_bio_PUBKEY)(void *, void *) = dw_host_dlsym(lib, "PEM_write_bio_PUBKEY");
    long (*BIO_ctrl)(void *, int, long, void *) = dw_host_dlsym(lib, "BIO_ctrl");
    if (!BIO_new || !BIO_s_mem || !PEM_write_bio_PUBKEY || !BIO_ctrl) return CFRetain(key);
    void *bio = BIO_new(BIO_s_mem());
    if (!bio) return CFRetain(key);
    if (PEM_write_bio_PUBKEY(bio, pk) == 1) {
        char *pem = NULL;
        long plen = BIO_ctrl(bio, 3, 0, &pem);
        if (pem && plen > 0) {
            uint8_t *der = pem_decode(pem, &plen);
            if (der) {
                DWKey *pub = (DWKey *)calloc(1, sizeof(DWKey));
                pub->retain = 0; pub->typeID = TID_KEY; pub->kind = k->kind; pub->isPublic = 1;
                pub->bits = k->bits; pub->data = der; pub->len = plen;
                return pub;
            }
        }
    }
    return CFRetain(key);
}

/* ECDSA-SHA256 / RSA-SHA256 signature: algorithm string contains "ecdsa" or
 * "rsa"; digest type is SHA256 for any algorithm containing "sha256"/"256". */
void *SecKeyCreateSignature(void *key, void *algorithm, void *data, void *error) {
    (void)error;
    DWKey *k = (DWKey *)key;
    if (!k || k->typeID != TID_KEY || !data) return NULL;
    void *lib = dw_crypto(); if (!lib) return NULL;
    extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
    char alg[64] = {0};
    if (algorithm) CFStringGetCString(algorithm, alg, sizeof alg, 0x08000100);
    int isEC = strstr(alg, "ecdsa") || strstr(alg, "ECDSA") || k->kind == 2;
    void *pk = dw_load_pkey(k);
    if (!pk) return NULL;
    void *(*EVP_MD_CTX_new)(void) = dw_host_dlsym(lib, "EVP_MD_CTX_new");
    int (*EVP_DigestSignInit)(void *, void **, void *, void *, void *) = dw_host_dlsym(lib, "EVP_DigestSignInit");
    int (*EVP_DigestSign)(void *, unsigned char *, size_t *, const unsigned char *, size_t) = dw_host_dlsym(lib, "EVP_DigestSign");
    void *(*EVP_sha256)(void) = dw_host_dlsym(lib, "EVP_sha256");
    void (*EVP_MD_CTX_free)(void *) = dw_host_dlsym(lib, "EVP_MD_CTX_free");
    if (!EVP_MD_CTX_new || !EVP_DigestSignInit || !EVP_DigestSign || !EVP_sha256) return NULL;
    (void)isEC;
    void *mctx = EVP_MD_CTX_new();
    if (!mctx || EVP_DigestSignInit(mctx, NULL, EVP_sha256(), NULL, pk) != 1) return NULL;
    long dlen = CFDataGetLength(data); const uint8_t *db = CFDataGetBytePtr(data);
    size_t siglen = 0;
    if (EVP_DigestSign(mctx, NULL, &siglen, db, (size_t)dlen) != 1) { EVP_MD_CTX_free(mctx); return NULL; }
    unsigned char *sig = (unsigned char *)malloc(siglen ? siglen : 1);
    if (!sig) { EVP_MD_CTX_free(mctx); return NULL; }
    if (EVP_DigestSign(mctx, sig, &siglen, db, (size_t)dlen) != 1) { free(sig); EVP_MD_CTX_free(mctx); return NULL; }
    EVP_MD_CTX_free(mctx);
    void *out = CFDataCreate(NULL, sig, (long)siglen);
    free(sig);
    return out;
}

unsigned char SecKeyVerifySignature(void *key, void *algorithm, void *data, void *signature, void *error) {
    (void)error;
    DWKey *k = (DWKey *)key;
    if (!k || k->typeID != TID_KEY || !data || !signature) return 0;
    void *lib = dw_crypto(); if (!lib) return 0;
    void *pk = dw_load_pkey(k);
    if (!pk) return 0;
    void *(*EVP_MD_CTX_new)(void) = dw_host_dlsym(lib, "EVP_MD_CTX_new");
    int (*EVP_DigestVerifyInit)(void *, void **, void *, void *, void *) = dw_host_dlsym(lib, "EVP_DigestVerifyInit");
    int (*EVP_DigestVerify)(void *, const unsigned char *, size_t, const unsigned char *, size_t) = dw_host_dlsym(lib, "EVP_DigestVerify");
    void *(*EVP_sha256)(void) = dw_host_dlsym(lib, "EVP_sha256");
    void (*EVP_MD_CTX_free)(void *) = dw_host_dlsym(lib, "EVP_MD_CTX_free");
    if (!EVP_MD_CTX_new || !EVP_DigestVerifyInit || !EVP_DigestVerify || !EVP_sha256) return 0;
    void *mctx = EVP_MD_CTX_new();
    if (!mctx || EVP_DigestVerifyInit(mctx, NULL, EVP_sha256(), NULL, pk) != 1) return 0;
    long dlen = CFDataGetLength(data); const uint8_t *db = CFDataGetBytePtr(data);
    long slen = CFDataGetLength(signature); const uint8_t *sb = CFDataGetBytePtr(signature);
    int ok = EVP_DigestVerify(mctx, sb, (size_t)slen, db, (size_t)dlen);
    EVP_MD_CTX_free(mctx);
    return ok == 1 ? 1 : 0;
}

/* RSA PKCS#1 v1.5 encrypt with public key / decrypt with private key. */
static void *dw_key_encrypt(DWKey *k, unsigned int padding, const uint8_t *plaintext, long plaintextLen, uint8_t *ciphertext, long *ciphertextLen) {
    (void)padding;
    if (!k || k->typeID != TID_KEY || !ciphertextLen) return NULL;
    void *lib = dw_crypto(); if (!lib) return NULL;
    void *pk = dw_load_pkey(k);
    if (!pk) return NULL;
    void *(*EVP_PKEY_CTX_new)(void *, void *) = dw_host_dlsym(lib, "EVP_PKEY_CTX_new");
    int (*EVP_PKEY_encrypt_init)(void *) = dw_host_dlsym(lib, "EVP_PKEY_encrypt_init");
    int (*EVP_PKEY_CTX_set_rsa_padding)(void *, int) = dw_host_dlsym(lib, "EVP_PKEY_CTX_set_rsa_padding");
    int (*EVP_PKEY_encrypt)(void *, unsigned char *, size_t *, const unsigned char *, size_t) = dw_host_dlsym(lib, "EVP_PKEY_encrypt");
    void (*EVP_PKEY_CTX_free)(void *) = dw_host_dlsym(lib, "EVP_PKEY_CTX_free");
    void *ctx = EVP_PKEY_CTX_new ? EVP_PKEY_CTX_new(pk, NULL) : NULL;
    if (!ctx || EVP_PKEY_encrypt_init(ctx) <= 0) return NULL;
    if (EVP_PKEY_CTX_set_rsa_padding) EVP_PKEY_CTX_set_rsa_padding(ctx, 1); /* RSA_PKCS1_PADDING */
    size_t outl = 0;
    const uint8_t *pb = plaintext;
    long plen = plaintextLen;
    if (EVP_PKEY_encrypt(ctx, NULL, &outl, pb, (size_t)plen) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    if (outl > (size_t)*ciphertextLen) { *ciphertextLen = (long)outl; EVP_PKEY_CTX_free(ctx); return NULL; }
    if (EVP_PKEY_encrypt(ctx, ciphertext, &outl, pb, (size_t)plen) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY_CTX_free(ctx);
    *ciphertextLen = (long)outl;
    return ciphertext;
}

static void *dw_key_decrypt(DWKey *k, unsigned int padding, const uint8_t *ciphertext, long ciphertextLen, uint8_t *plaintext, long *plaintextLen) {
    (void)padding;
    if (!k || k->typeID != TID_KEY || !plaintextLen) return NULL;
    void *lib = dw_crypto(); if (!lib) return NULL;
    void *pk = dw_load_pkey(k);
    if (!pk) return NULL;
    void *(*EVP_PKEY_CTX_new)(void *, void *) = dw_host_dlsym(lib, "EVP_PKEY_CTX_new");
    int (*EVP_PKEY_decrypt_init)(void *) = dw_host_dlsym(lib, "EVP_PKEY_decrypt_init");
    int (*EVP_PKEY_CTX_set_rsa_padding)(void *, int) = dw_host_dlsym(lib, "EVP_PKEY_CTX_set_rsa_padding");
    int (*EVP_PKEY_decrypt)(void *, unsigned char *, size_t *, const unsigned char *, size_t) = dw_host_dlsym(lib, "EVP_PKEY_decrypt");
    void (*EVP_PKEY_CTX_free)(void *) = dw_host_dlsym(lib, "EVP_PKEY_CTX_free");
    void *ctx = EVP_PKEY_CTX_new ? EVP_PKEY_CTX_new(pk, NULL) : NULL;
    if (!ctx || EVP_PKEY_decrypt_init(ctx) <= 0) return NULL;
    if (EVP_PKEY_CTX_set_rsa_padding) EVP_PKEY_CTX_set_rsa_padding(ctx, 1);
    size_t outl = 0;
    if (EVP_PKEY_decrypt(ctx, NULL, &outl, ciphertext, (size_t)ciphertextLen) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    if (outl > (size_t)*plaintextLen) { *plaintextLen = (long)outl; EVP_PKEY_CTX_free(ctx); return NULL; }
    if (EVP_PKEY_decrypt(ctx, plaintext, &outl, ciphertext, (size_t)ciphertextLen) <= 0) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY_CTX_free(ctx);
    *plaintextLen = (long)outl;
    return plaintext;
}

/* ---- real crypto via the host's OpenSSL (libcrypto.so.3, dlopen) ----------
 * Used for SecKeyCreateRandomKey / SecKeyCreateSignature / SecKeyVerifySignature
 * / SecKeyEncrypt / SecKeyDecrypt (RSA PKCS#1 v1.5, EC P-256 ECDSA-SHA256).
 * The dlsym'd EVP API is tiny: keygen, digest-sign/verify, public encrypt /
 * private decrypt.  If libcrypto is absent the functions fail cleanly. */

static void *dw_crypto(void) {
    static void *lib = NULL; static int tried = 0;
    if (!tried) { tried = 1; lib = dw_host_dlopen("libcrypto.so.3", 2); if (!lib) lib = dw_host_dlopen("libcrypto.so", 2); }
    return lib;
}

/* PEM <-> DER (base64 with 64-col lines); enough for OpenSSL PEM_read_bio_*. */
static const char B64[] = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";
static char *pem_encode(const char *label, const uint8_t *der, long len) {
    long lines = (len + 2) / 3;
    long cap = 64 + lines * 65 + 32;
    char *out = (char *)malloc((size_t)cap);
    if (!out) return NULL;
    long o = snprintf(out, (size_t)cap, "-----BEGIN %s-----\n", label);
    long i = 0; int col = 0;
    while (i < len) {
        long n = len - i; if (n > 3) n = 3;
        uint32_t v = ((uint32_t)der[i] << 16) | (n > 1 ? ((uint32_t)der[i+1] << 8) : 0) | (n > 2 ? der[i+2] : 0);
        out[o++] = B64[(v >> 18) & 63]; out[o++] = B64[(v >> 12) & 63];
        out[o++] = n > 1 ? B64[(v >> 6) & 63] : '='; out[o++] = n > 2 ? B64[v & 63] : '=';
        col += 4; i += 3;
        if (col >= 64) { out[o++] = '\n'; col = 0; }
    }
    if (col) out[o++] = '\n';
    o += snprintf(out + o, (size_t)(cap - o), "-----END %s-----\n", label);
    return out;
}
static int b64v(int c) {
    if (c >= 'A' && c <= 'Z') return c - 'A';
    if (c >= 'a' && c <= 'z') return c - 'a' + 26;
    if (c >= '0' && c <= '9') return c - '0' + 52;
    if (c == '+') return 62; if (c == '/') return 63;
    return -1;
}
/* Returns malloc'd DER or NULL. */
static uint8_t *pem_decode(const char *pem, long *outLen) {
    const char *b = strstr(pem, "-----BEGIN ");
    if (!b) return NULL;
    b = strchr(b, '\n'); if (!b) return NULL;
    b++;
    const char *e = strstr(b, "-----END ");
    if (!e) return NULL;
    size_t cap = (size_t)(e - b) + 8, o = 0;
    uint8_t *out = (uint8_t *)malloc(cap);
    int v = 0, n = 0;
    for (const char *p = b; p < e; p++) {
        if (*p == '\n' || *p == '\r' || *p == ' ') continue;
        if (*p == '=') { v <<= 6; n += 6; }
        else { int x = b64v((unsigned char)*p); if (x < 0) continue; v = (v << 6) | x; n += 6; }
        if (n >= 8) { n -= 8; out[o++] = (uint8_t)((v >> n) & 0xff); }
    }
    *outLen = (long)o;
    return out;
}

/* Generate an RSA-2048 or EC P-256 keypair; returns a private DWKey whose
 * PKCS#8 DER is stored in data (EC: SEC1 inner octets stripped to raw key);
 * the public half is kept in the owner's public counterpart (created lazily
 * by SecKeyCopyPublicKey). */
void *SecKeyCreateRandomKey(void *attrs, void *error) {
    (void)error;
    void *lib = dw_crypto(); if (!lib) return NULL;
    extern void *CFDictionaryGetValue(void *d, const void *k);
    extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
    extern int CFNumberGetValue(void *n, int type, void *out);
    int isEC = 0, bits = 2048;
    if (attrs) {
        /* kSecAttrKeyType ("ktyp") = kSecAttrKeyTypeEC/"73EC" or RSA/"1RSA" */
        const void *kt = CFDictionaryGetValue(attrs, (const void *)kSecAttrKeyType);
        if (kt) { char t[32] = {0}; if (CFStringGetCString((void *)kt, t, sizeof t, 0x08000100) && (strstr(t, "EC") || strstr(t, "73"))) isEC = 1; }
        const void *kb = CFDictionaryGetValue(attrs, (const void *)kSecAttrKeySizeInBits);
        if (kb) { int v = 0; if (CFNumberGetValue((void *)kb, 9 /* SInt32 */, &v) && v > 0) bits = v; }
        const void *kcls = CFDictionaryGetValue(attrs, (const void *)kSecAttrKeyClass);
        if (kcls) { char t[32] = {0}; if (CFStringGetCString((void *)kcls, t, sizeof t, 0x08000100) && strstr(t, "pub")) { /* public attrs: still random private */ } }
    }
    void *(*EVP_PKEY_CTX_new_id)(int, void *) = dw_host_dlsym(lib, "EVP_PKEY_CTX_new_id");
    void *(*EVP_PKEY_keygen_init)(void *) = dw_host_dlsym(lib, "EVP_PKEY_keygen_init");
    int (*EVP_PKEY_CTX_set_rsa_keygen_bits)(void *, int) = dw_host_dlsym(lib, "EVP_PKEY_CTX_set_rsa_keygen_bits");
    int (*EVP_PKEY_CTX_set_ec_paramgen_curve_nid)(void *, int) = dw_host_dlsym(lib, "EVP_PKEY_CTX_set_ec_paramgen_curve_nid");
    int (*EVP_PKEY_keygen)(void *, void **) = dw_host_dlsym(lib, "EVP_PKEY_keygen");
    void (*EVP_PKEY_CTX_free)(void *) = dw_host_dlsym(lib, "EVP_PKEY_CTX_free");
    int (*EVP_PKEY_get_base_id)(const void *) = dw_host_dlsym(lib, "EVP_PKEY_get_base_id");
    int (*EVP_PKEY_get_bits)(const void *) = dw_host_dlsym(lib, "EVP_PKEY_get_bits");
    void *(*BIO_new)(void *) = dw_host_dlsym(lib, "BIO_new");
    void *(*BIO_s_mem)(void) = dw_host_dlsym(lib, "BIO_s_mem");
    int (*PEM_write_bio_PrivateKey)(void *, void *, void *, void *, int, void *, void *) = dw_host_dlsym(lib, "PEM_write_bio_PrivateKey");
    long (*BIO_ctrl)(void *, int, long, void *) = dw_host_dlsym(lib, "BIO_ctrl");
    if (!EVP_PKEY_CTX_new_id || !EVP_PKEY_keygen_init || !EVP_PKEY_keygen || !PEM_write_bio_PrivateKey || !BIO_new || !BIO_s_mem || !BIO_ctrl) return NULL;
    int nid = isEC ? 408 /* EVP_PKEY_EC */ : 6 /* EVP_PKEY_RSA */;
    void *ctx = EVP_PKEY_CTX_new_id(nid, NULL);
    if (!ctx || EVP_PKEY_keygen_init(ctx) <= 0) { if (ctx) EVP_PKEY_CTX_free(ctx); return NULL; }
    if (isEC) { if (EVP_PKEY_CTX_set_ec_paramgen_curve_nid) EVP_PKEY_CTX_set_ec_paramgen_curve_nid(ctx, 415); }
    else if (EVP_PKEY_CTX_set_rsa_keygen_bits) EVP_PKEY_CTX_set_rsa_keygen_bits(ctx, bits);
    void *pkey = NULL;
    if (EVP_PKEY_keygen(ctx, &pkey) <= 0 || !pkey) { EVP_PKEY_CTX_free(ctx); return NULL; }
    EVP_PKEY_CTX_free(ctx);
    void *bio = BIO_new(BIO_s_mem());
    if (!bio) return NULL;
    if (PEM_write_bio_PrivateKey(bio, pkey, NULL, NULL, 0, NULL, NULL) != 1) return NULL;
    char *pem = NULL;
    long plen = BIO_ctrl(bio, 3 /* BIO_CTRL_INFO */, 0, &pem);
    if (!pem || plen <= 0) return NULL;
    uint8_t *der = NULL; long dlen = 0;
    der = pem_decode(pem, &dlen);
    if (!der) return NULL;
    DWKey *k = (DWKey *)calloc(1, sizeof(DWKey));
    k->retain = 0; k->typeID = TID_KEY; k->kind = isEC ? 2 : 1; k->isPublic = 0;
    k->bits = (EVP_PKEY_get_bits && pkey) ? EVP_PKEY_get_bits(pkey) : bits;
    k->data = der; k->len = dlen;
    return k;
}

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

/* OSStatus-style deprecated API + modern CFData-returning API. */
int SecKeyEncrypt(void *key, unsigned int padding, const uint8_t *plainText, size_t plainTextLen, uint8_t *cipherText, size_t *cipherTextLen) {
    if (!cipherText || !cipherTextLen) return -50;
    long cl = (long)*cipherTextLen;
    if (!dw_key_encrypt((DWKey *)key, padding, plainText, (long)plainTextLen, cipherText, &cl)) return -50;
    *cipherTextLen = (size_t)cl;
    return 0;
}
int SecKeyDecrypt(void *key, unsigned int padding, const uint8_t *cipherText, size_t cipherTextLen, uint8_t *plainText, size_t *plainTextLen) {
    if (!plainText || !plainTextLen) return -50;
    long pl = (long)*plainTextLen;
    if (!dw_key_decrypt((DWKey *)key, padding, cipherText, (long)cipherTextLen, plainText, &pl)) return -50;
    *plainTextLen = (size_t)pl;
    return 0;
}
void *SecKeyCreateEncryptedData(void *key, void *algorithm, void *plaintext, void *error) {
    (void)algorithm; (void)error;
    uint8_t buf[1024]; long len = sizeof buf;
    const uint8_t *pb = CFDataGetBytePtr(plaintext); long plen = CFDataGetLength(plaintext);
    if (!dw_key_encrypt((DWKey *)key, 1, pb, plen, buf, &len)) return NULL;
    return CFDataCreate(NULL, buf, len);
}
void *SecKeyCreateDecryptedData(void *key, void *algorithm, void *ciphertext, void *error) {
    (void)algorithm; (void)error;
    uint8_t buf[1024]; long len = sizeof buf;
    const uint8_t *cb = CFDataGetBytePtr(ciphertext); long clen = CFDataGetLength(ciphertext);
    if (!dw_key_decrypt((DWKey *)key, 1, cb, clen, buf, &len)) return NULL;
    return CFDataCreate(NULL, buf, len);
}
