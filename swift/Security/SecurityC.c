// P28.2: Security CFString key constants (real CFStringRef globals) and thin
// C forwarders to the Rust CoreFoundation runtime (Swift cannot call them
// directly because CoreFoundation is a Rust dylib with no Swift module).
#include <stddef.h>
#include <stdint.h>

extern void *CFStringCreateWithCString(void *alloc, const char *s, uint32_t enc);
extern int CFStringGetCString(void *s, char *buf, long n, uint32_t enc);
extern void *CFDictionaryGetValue(void *d, const void *k);
extern long CFDictionaryGetCount(void *d);
extern void CFDictionaryGetKeysAndValues(void *d, void **keys, void **vals);
extern void *CFRetain(void *p);
extern void CFRelease(void *p);
extern long CFDataGetLength(void *d);
extern const uint8_t *CFDataGetBytePtr(void *d);
extern void *CFDataCreate(void *alloc, const uint8_t *bytes, long len);
extern unsigned long CFGetTypeID(void *p);
extern unsigned long CFStringGetTypeID(void);
extern unsigned long CFDataGetTypeID(void);
extern unsigned long CFDictionaryGetTypeID(void);
extern void *CFArrayCreateMutable(void *alloc, long cap, const void *cb);
extern void CFArrayAppendValue(void *a, const void *v);

void *dwSecCFStringCreate(void *a, const char *s, uint32_t e) { return CFStringCreateWithCString(a, s, e); }
int dwSecCFStringGetCString(void *s, char *b, long n, uint32_t e) { return CFStringGetCString(s, b, n, e); }
void *dwSecCFDictGetValue(void *d, const void *k) { return CFDictionaryGetValue(d, k); }
long dwSecCFDictCount(void *d) { return CFDictionaryGetCount(d); }
void dwSecCFDictKeysValues(void *d, void **k, void **v) { CFDictionaryGetKeysAndValues(d, k, v); }
void *dwSecCFRetain(void *p) { return CFRetain(p); }
void dwSecCFRelease(void *p) { CFRelease(p); }
long dwSecCFDataLen(void *d) { return CFDataGetLength(d); }
const uint8_t *dwSecCFDataBytes(void *d) { return CFDataGetBytePtr(d); }
void *dwSecCFDataCreate(void *a, const uint8_t *b, long n) { return CFDataCreate(a, b, n); }
unsigned long dwSecCFGetTypeID(void *p) { return CFGetTypeID(p); }
unsigned long dwSecCFStringTypeID(void) { return CFStringGetTypeID(); }
unsigned long dwSecCFDataTypeID(void) { return CFDataGetTypeID(); }
unsigned long dwSecCFDictTypeID(void) { return CFDictionaryGetTypeID(); }
void *dwSecCFArrayCreateMutable(void *a, long c, const void *cb) { return CFArrayCreateMutable(a, c, cb); }
void dwSecCFArrayAppendValue(void *a, const void *v) { CFArrayAppendValue(a, v); }

// CFStringRef globals (their initializers are pointers to __cstring strings).
#define SECSTR(name, val) const void *name = 0
SECSTR(kSecClass, "class");
SECSTR(kSecClassGenericPassword, "genp");
SECSTR(kSecClassInternetPassword, "inet");
SECSTR(kSecClassCertificate, "cert");
SECSTR(kSecClassKey, "keys");
SECSTR(kSecClassIdentity, "idnt");
SECSTR(kSecAttrAccessible, "pdmn");
SECSTR(kSecAttrAccess, "accc");
SECSTR(kSecAttrAccessControl, "accc");
SECSTR(kSecAttrAccessGroup, "agrp");
SECSTR(kSecAttrSynchronizable, "sync");
SECSTR(kSecAttrSynchronizableAny, "syna");
SECSTR(kSecAttrCreationDate, "cdat");
SECSTR(kSecAttrModificationDate, "mdat");
SECSTR(kSecAttrDescription, "desc");
SECSTR(kSecAttrComment, "cmmt");
SECSTR(kSecAttrCreator, "crtr");
SECSTR(kSecAttrType, "type");
SECSTR(kSecAttrLabel, "labl");
SECSTR(kSecAttrIsInvisible, "invi");
SECSTR(kSecAttrIsNegative, "nega");
SECSTR(kSecAttrAccount, "acct");
SECSTR(kSecAttrService, "svce");
SECSTR(kSecAttrGeneric, "gena");
SECSTR(kSecAttrSecurityDomain, "sdmn");
SECSTR(kSecAttrServer, "srvr");
SECSTR(kSecAttrProtocol, "ptcl");
SECSTR(kSecAttrAuthenticationType, "atyp");
SECSTR(kSecAttrPort, "port");
SECSTR(kSecAttrPath, "path");
SECSTR(kSecAttrSubject, "subj");
SECSTR(kSecAttrIssuer, "issu");
SECSTR(kSecAttrSerialNumber, "snbr");
SECSTR(kSecAttrSubjectKeyID, "skid");
SECSTR(kSecAttrPublicKeyHash, "pkht");
SECSTR(kSecAttrCertificateType, "ctyp");
SECSTR(kSecAttrCertificateEncoding, "cenc");
SECSTR(kSecAttrKeyClass, "kcls");
SECSTR(kSecAttrApplicationLabel, "klbl");
SECSTR(kSecAttrIsPermanent, "perm");
SECSTR(kSecAttrIsSensitive, "sens");
SECSTR(kSecAttrIsExtractable, "extr");
SECSTR(kSecAttrApplicationTag, "tag ");
SECSTR(kSecAttrKeyType, "ktyp");
SECSTR(kSecAttrKeySizeInBits, "bsiz");
SECSTR(kSecAttrEffectiveKeySize, "esiz");
SECSTR(kSecAttrCanEncrypt, "encr");
SECSTR(kSecAttrCanDecrypt, "decr");
SECSTR(kSecAttrCanDerive, "drve");
SECSTR(kSecAttrCanSign, "sign");
SECSTR(kSecAttrCanVerify, "vrfy");
SECSTR(kSecAttrCanWrap, "wrap");
SECSTR(kSecAttrCanUnwrap, "unwr");
SECSTR(kSecMatchLimit, "m_Limit");
SECSTR(kSecMatchLimitOne, "m_LimitOne");
SECSTR(kSecMatchLimitAll, "m_LimitAll");
SECSTR(kSecReturnData, "r_Data");
SECSTR(kSecValueData, "v_Data");
SECSTR(kSecUseDataProtectionKeychain, "u_DPK");
SECSTR(kSecAttrKeyClassPublic, "0pub");
SECSTR(kSecAttrKeyClassPrivate, "1prv");
SECSTR(kSecAttrKeyClassSymmetric, "2sym");
SECSTR(kSecAttrKeyTypeRSA, "1RSA");
SECSTR(kSecAttrKeyTypeDSA, "2DSA");
SECSTR(kSecAttrKeyTypeAES, "3AES");
SECSTR(kSecAttrKeyTypeEC, "73EC");
SECSTR(kSecAttrKeyTypeECSECPrimeRandom, "73EC");

__attribute__((constructor)) static void sec_init_globals(void) {
    kSecClass = CFStringCreateWithCString(0, "class", 0x08000100);
    kSecClassGenericPassword = CFStringCreateWithCString(0, "genp", 0x08000100);
    kSecClassInternetPassword = CFStringCreateWithCString(0, "inet", 0x08000100);
    kSecClassCertificate = CFStringCreateWithCString(0, "cert", 0x08000100);
    kSecClassKey = CFStringCreateWithCString(0, "keys", 0x08000100);
    kSecClassIdentity = CFStringCreateWithCString(0, "idnt", 0x08000100);
    kSecAttrAccessible = CFStringCreateWithCString(0, "pdmn", 0x08000100);
    kSecAttrAccess = CFStringCreateWithCString(0, "accc", 0x08000100);
    kSecAttrAccessControl = CFStringCreateWithCString(0, "accc", 0x08000100);
    kSecAttrAccessGroup = CFStringCreateWithCString(0, "agrp", 0x08000100);
    kSecAttrSynchronizable = CFStringCreateWithCString(0, "sync", 0x08000100);
    kSecAttrSynchronizableAny = CFStringCreateWithCString(0, "syna", 0x08000100);
    kSecAttrCreationDate = CFStringCreateWithCString(0, "cdat", 0x08000100);
    kSecAttrModificationDate = CFStringCreateWithCString(0, "mdat", 0x08000100);
    kSecAttrDescription = CFStringCreateWithCString(0, "desc", 0x08000100);
    kSecAttrComment = CFStringCreateWithCString(0, "cmmt", 0x08000100);
    kSecAttrCreator = CFStringCreateWithCString(0, "crtr", 0x08000100);
    kSecAttrType = CFStringCreateWithCString(0, "type", 0x08000100);
    kSecAttrLabel = CFStringCreateWithCString(0, "labl", 0x08000100);
    kSecAttrIsInvisible = CFStringCreateWithCString(0, "invi", 0x08000100);
    kSecAttrIsNegative = CFStringCreateWithCString(0, "nega", 0x08000100);
    kSecAttrAccount = CFStringCreateWithCString(0, "acct", 0x08000100);
    kSecAttrService = CFStringCreateWithCString(0, "svce", 0x08000100);
    kSecAttrGeneric = CFStringCreateWithCString(0, "gena", 0x08000100);
    kSecAttrSecurityDomain = CFStringCreateWithCString(0, "sdmn", 0x08000100);
    kSecAttrServer = CFStringCreateWithCString(0, "srvr", 0x08000100);
    kSecAttrProtocol = CFStringCreateWithCString(0, "ptcl", 0x08000100);
    kSecAttrAuthenticationType = CFStringCreateWithCString(0, "atyp", 0x08000100);
    kSecAttrPort = CFStringCreateWithCString(0, "port", 0x08000100);
    kSecAttrPath = CFStringCreateWithCString(0, "path", 0x08000100);
    kSecAttrSubject = CFStringCreateWithCString(0, "subj", 0x08000100);
    kSecAttrIssuer = CFStringCreateWithCString(0, "issu", 0x08000100);
    kSecAttrSerialNumber = CFStringCreateWithCString(0, "snbr", 0x08000100);
    kSecAttrSubjectKeyID = CFStringCreateWithCString(0, "skid", 0x08000100);
    kSecAttrPublicKeyHash = CFStringCreateWithCString(0, "pkht", 0x08000100);
    kSecAttrCertificateType = CFStringCreateWithCString(0, "ctyp", 0x08000100);
    kSecAttrCertificateEncoding = CFStringCreateWithCString(0, "cenc", 0x08000100);
    kSecAttrKeyClass = CFStringCreateWithCString(0, "kcls", 0x08000100);
    kSecAttrApplicationLabel = CFStringCreateWithCString(0, "klbl", 0x08000100);
    kSecAttrIsPermanent = CFStringCreateWithCString(0, "perm", 0x08000100);
    kSecAttrIsSensitive = CFStringCreateWithCString(0, "sens", 0x08000100);
    kSecAttrIsExtractable = CFStringCreateWithCString(0, "extr", 0x08000100);
    kSecAttrApplicationTag = CFStringCreateWithCString(0, "tag ", 0x08000100);
    kSecAttrKeyType = CFStringCreateWithCString(0, "ktyp", 0x08000100);
    kSecAttrKeySizeInBits = CFStringCreateWithCString(0, "bsiz", 0x08000100);
    kSecAttrEffectiveKeySize = CFStringCreateWithCString(0, "esiz", 0x08000100);
    kSecAttrCanEncrypt = CFStringCreateWithCString(0, "encr", 0x08000100);
    kSecAttrCanDecrypt = CFStringCreateWithCString(0, "decr", 0x08000100);
    kSecAttrCanDerive = CFStringCreateWithCString(0, "drve", 0x08000100);
    kSecAttrCanSign = CFStringCreateWithCString(0, "sign", 0x08000100);
    kSecAttrCanVerify = CFStringCreateWithCString(0, "vrfy", 0x08000100);
    kSecAttrCanWrap = CFStringCreateWithCString(0, "wrap", 0x08000100);
    kSecAttrCanUnwrap = CFStringCreateWithCString(0, "unwr", 0x08000100);
    kSecMatchLimit = CFStringCreateWithCString(0, "m_Limit", 0x08000100);
    kSecMatchLimitOne = CFStringCreateWithCString(0, "m_LimitOne", 0x08000100);
    kSecMatchLimitAll = CFStringCreateWithCString(0, "m_LimitAll", 0x08000100);
    kSecReturnData = CFStringCreateWithCString(0, "r_Data", 0x08000100);
    kSecValueData = CFStringCreateWithCString(0, "v_Data", 0x08000100);
    kSecUseDataProtectionKeychain = CFStringCreateWithCString(0, "u_DPK", 0x08000100);
    kSecAttrKeyClassPublic = CFStringCreateWithCString(0, "0pub", 0x08000100);
    kSecAttrKeyClassPrivate = CFStringCreateWithCString(0, "1prv", 0x08000100);
    kSecAttrKeyClassSymmetric = CFStringCreateWithCString(0, "2sym", 0x08000100);
    kSecAttrKeyTypeRSA = CFStringCreateWithCString(0, "1RSA", 0x08000100);
    kSecAttrKeyTypeDSA = CFStringCreateWithCString(0, "2DSA", 0x08000100);
    kSecAttrKeyTypeAES = CFStringCreateWithCString(0, "3AES", 0x08000100);
    kSecAttrKeyTypeEC = CFStringCreateWithCString(0, "73EC", 0x08000100);
    kSecAttrKeyTypeECSECPrimeRandom = CFStringCreateWithCString(0, "73EC", 0x08000100);
}
