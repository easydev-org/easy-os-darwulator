// P3.3 CryptoKit shim: SHA256/SHA512/Insecure.MD5/SHA1, HMAC, SymmetricKey,
// AES-GCM (Nonce/SealedBox), P256.Signing (ECDSA).  All primitives call the
// host OpenSSL libcrypto.so.3 through dw_host_dlopen/dw_host_dlsym, so the
// digests/MACs/ciphertexts match real CryptoKit byte-for-byte.
import Foundation

@_silgen_name("dw_host_dlopen")
private func _ckDlopen(_ name: UnsafePointer<CChar>?, _ flags: Int32) -> UnsafeMutableRawPointer?
@_silgen_name("dw_host_dlsym")
private func _ckDlsym(_ handle: UnsafeMutableRawPointer?, _ name: UnsafePointer<CChar>?) -> UnsafeMutableRawPointer?

// ---- libcrypto binding ----------------------------------------------------
private struct CKLib {
    var tried = false
    var ok = false
    var h: UnsafeMutableRawPointer?
    var SHA256: (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>)?
    var SHA512: (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>)?
    var MD5: (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>)?
    var SHA1: (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>)?
    var HMAC: (@convention(c) (UnsafeRawPointer?, UnsafePointer<UInt8>?, Int, UnsafePointer<UInt8>?, Int, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<UInt8>?)?
    var EVP_CIPHER_CTX_new: (@convention(c) () -> UnsafeMutableRawPointer?)?
    var EVP_CIPHER_CTX_free: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?
    var EVP_aes_256_gcm: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_aes_128_gcm: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_EncryptInit_ex: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafePointer<UInt8>?, UnsafePointer<UInt8>?) -> Int32)?
    var EVP_DecryptInit_ex: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafePointer<UInt8>?, UnsafePointer<UInt8>?) -> Int32)?
    var EVP_EncryptUpdate: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?, UnsafePointer<UInt8>?, Int32) -> Int32)?
    var EVP_DecryptUpdate: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?, UnsafePointer<UInt8>?, Int32) -> Int32)?
    var EVP_EncryptFinal_ex: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?) -> Int32)?
    var EVP_DecryptFinal_ex: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?) -> Int32)?
    var EVP_CIPHER_CTX_ctrl: (@convention(c) (UnsafeMutableRawPointer?, Int32, Int32, UnsafeMutableRawPointer?) -> Int32)?
    var EVP_PKEY_new: (@convention(c) () -> UnsafeMutableRawPointer?)?
    var EVP_PKEY_free: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?
    var EVP_PKEY_CTX_new_id: (@convention(c) (Int32, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?)?
    var EVP_PKEY_CTX_free: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?
    var EVP_PKEY_keygen_init: (@convention(c) (UnsafeMutableRawPointer?) -> Int32)?
    var EVP_PKEY_keygen: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32)?
    var EVP_PKEY_get_raw_public_key: (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int>?) -> Int32)?
    var EVP_PKEY_get_raw_private_key: (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int>?) -> Int32)?
    var EVP_DigestSignInit: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32)?
    var EVP_DigestSign: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int>?, UnsafePointer<UInt8>?, Int) -> Int32)?
    var EVP_DigestVerifyInit: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32)?
    var EVP_DigestVerify: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int, UnsafePointer<UInt8>?, Int) -> Int32)?
    var EVP_MD_CTX_new: (@convention(c) () -> UnsafeMutableRawPointer?)?
    var EVP_MD_CTX_free: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?
    var EVP_sha256: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_sha512: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_sha384: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_md5: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_sha1: (@convention(c) () -> UnsafeRawPointer?)?
    var EVP_PKEY_new_raw_public_key: (@convention(c) (Int32, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int) -> UnsafeMutableRawPointer?)?
    var EVP_PKEY_new_raw_private_key: (@convention(c) (Int32, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int) -> UnsafeMutableRawPointer?)?
    var EVP_PKEY_CTX_new: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?)?
    var EVP_PKEY_CTX_set_ec_paramgen_curve_nid: (@convention(c) (UnsafeMutableRawPointer?, Int32) -> Int32)?
    var ECDSA_size: (@convention(c) (UnsafeRawPointer?) -> Int)?
    var EC_KEY_new_by_curve_name: (@convention(c) (Int32) -> UnsafeMutableRawPointer?)?
    var EC_KEY_generate_key: (@convention(c) (UnsafeMutableRawPointer?) -> Int32)?
    var EC_KEY_free: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?
    var EC_KEY_get0_private_key: (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?)?
    var EC_KEY_get0_public_key: (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?)?
    var EC_KEY_get0_group: (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?)?
    var EC_KEY_set_private_key: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32)?
    var EC_KEY_set_public_key: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32)?
    var BN_bin2bn: (@convention(c) (UnsafePointer<UInt8>?, Int32, UnsafeMutableRawPointer?) -> UnsafeRawPointer?)?
    var BN_bn2bin: (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?) -> Int32)?
    var EC_POINT_new: (@convention(c) (UnsafeRawPointer?) -> UnsafeMutableRawPointer?)?
    var EC_POINT_free: (@convention(c) (UnsafeMutableRawPointer?) -> Void)?
    var EC_POINT_oct2point: (@convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int, UnsafeMutableRawPointer?) -> Int32)?
    var EC_POINT_point2oct: (@convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, Int32, UnsafeMutablePointer<UInt8>?, Int, UnsafeMutableRawPointer?) -> Int)?
    var EVP_PKEY_set1_EC_KEY: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32)?
    var EVP_PKEY_get1_EC_KEY: (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?)?
    var i2d_PrivateKey: (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?) -> Int32)?
    var d2i_PrivateKey: (@convention(c) (Int32, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutablePointer<UnsafePointer<UInt8>?>?, Int) -> UnsafeMutableRawPointer?)?
    var i2d_PUBKEY: (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?) -> Int32)?
    var d2i_PUBKEY: (@convention(c) (UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutablePointer<UnsafePointer<UInt8>?>?, Int) -> UnsafeMutableRawPointer?)?
    var BIO_new: (@convention(c) (UnsafeRawPointer?) -> UnsafeMutableRawPointer?)?
    var BIO_s_mem: (@convention(c) () -> UnsafeRawPointer?)?
    var BIO_new_mem_buf: (@convention(c) (UnsafeRawPointer?, Int32) -> UnsafeMutableRawPointer?)?
    var BIO_ctrl: (@convention(c) (UnsafeMutableRawPointer?, Int32, Int, UnsafeMutableRawPointer?) -> Int)?
    var BIO_free: (@convention(c) (UnsafeMutableRawPointer?) -> Int32)?
    var PEM_write_bio_PrivateKey: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?, Int, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32)?
    var PEM_write_bio_PUBKEY: (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32)?
    var PEM_read_bio_PrivateKey: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?)?
    var PEM_read_bio_PUBKEY: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?)?
    var EVP_PKEY_get_base_id: (@convention(c) (UnsafeRawPointer?) -> Int32)?
    var EVP_PKEY_get_bits: (@convention(c) (UnsafeRawPointer?) -> Int32)?
    var d2i_PKCS8PrivateKey_bio: (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?)?
    var d2i_AutoPrivateKey: (@convention(c) (UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutablePointer<UnsafePointer<UInt8>?>?, Int) -> UnsafeMutableRawPointer?)?
}
nonisolated(unsafe) private var _ckLib = CKLib()

private func _ckLoad() -> CKLib {
    if _ckLib.tried { return _ckLib }
    _ckLib.tried = true
    var h = _ckDlopen("libcrypto.so.3", 2)
    if h == nil { h = _ckDlopen("libcrypto.so", 2) }
    guard let hh = h else { return _ckLib }
    _ckLib.h = hh
    func sym<T>(_ n: String, _ t: T.Type) -> T? {
        let p = n.withCString { _ckDlsym(hh, $0) }
        guard let p = p else { return nil }
        return unsafeBitCast(p, to: T.self)
    }
    _ckLib.SHA256 = sym("SHA256", (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>).self)
    _ckLib.SHA512 = sym("SHA512", (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>).self)
    _ckLib.MD5 = sym("MD5", (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>).self)
    _ckLib.SHA1 = sym("SHA1", (@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>).self)
    _ckLib.HMAC = sym("HMAC", (@convention(c) (UnsafeRawPointer?, UnsafePointer<UInt8>?, Int, UnsafePointer<UInt8>?, Int, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<UInt32>?) -> UnsafeMutablePointer<UInt8>?).self)
    _ckLib.EVP_CIPHER_CTX_new = sym("EVP_CIPHER_CTX_new", (@convention(c) () -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_CIPHER_CTX_free = sym("EVP_CIPHER_CTX_free", (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)
    _ckLib.EVP_aes_256_gcm = sym("EVP_aes_256_gcm", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_aes_128_gcm = sym("EVP_aes_128_gcm", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_EncryptInit_ex = sym("EVP_EncryptInit_ex", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafePointer<UInt8>?, UnsafePointer<UInt8>?) -> Int32).self)
    _ckLib.EVP_DecryptInit_ex = sym("EVP_DecryptInit_ex", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafePointer<UInt8>?, UnsafePointer<UInt8>?) -> Int32).self)
    _ckLib.EVP_EncryptUpdate = sym("EVP_EncryptUpdate", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?, UnsafePointer<UInt8>?, Int32) -> Int32).self)
    _ckLib.EVP_DecryptUpdate = sym("EVP_DecryptUpdate", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?, UnsafePointer<UInt8>?, Int32) -> Int32).self)
    _ckLib.EVP_EncryptFinal_ex = sym("EVP_EncryptFinal_ex", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?) -> Int32).self)
    _ckLib.EVP_DecryptFinal_ex = sym("EVP_DecryptFinal_ex", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int32>?) -> Int32).self)
    _ckLib.EVP_CIPHER_CTX_ctrl = sym("EVP_CIPHER_CTX_ctrl", (@convention(c) (UnsafeMutableRawPointer?, Int32, Int32, UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.EVP_PKEY_new = sym("EVP_PKEY_new", (@convention(c) () -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_PKEY_free = sym("EVP_PKEY_free", (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)
    _ckLib.EVP_PKEY_CTX_new_id = sym("EVP_PKEY_CTX_new_id", (@convention(c) (Int32, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_PKEY_CTX_free = sym("EVP_PKEY_CTX_free", (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)
    _ckLib.EVP_PKEY_keygen_init = sym("EVP_PKEY_keygen_init", (@convention(c) (UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.EVP_PKEY_keygen = sym("EVP_PKEY_keygen", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32).self)
    _ckLib.EVP_PKEY_get_raw_public_key = sym("EVP_PKEY_get_raw_public_key", (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int>?) -> Int32).self)
    _ckLib.EVP_PKEY_get_raw_private_key = sym("EVP_PKEY_get_raw_private_key", (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int>?) -> Int32).self)
    _ckLib.EVP_DigestSignInit = sym("EVP_DigestSignInit", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.EVP_DigestSign = sym("EVP_DigestSign", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UInt8>?, UnsafeMutablePointer<Int>?, UnsafePointer<UInt8>?, Int) -> Int32).self)
    _ckLib.EVP_DigestVerifyInit = sym("EVP_DigestVerifyInit", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.EVP_DigestVerify = sym("EVP_DigestVerify", (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int, UnsafePointer<UInt8>?, Int) -> Int32).self)
    _ckLib.EVP_MD_CTX_new = sym("EVP_MD_CTX_new", (@convention(c) () -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_MD_CTX_free = sym("EVP_MD_CTX_free", (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)
    _ckLib.EVP_sha256 = sym("EVP_sha256", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_sha512 = sym("EVP_sha512", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_sha384 = sym("EVP_sha384", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_md5 = sym("EVP_md5", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_sha1 = sym("EVP_sha1", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.EVP_PKEY_new_raw_public_key = sym("EVP_PKEY_new_raw_public_key", (@convention(c) (Int32, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int) -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_PKEY_new_raw_private_key = sym("EVP_PKEY_new_raw_private_key", (@convention(c) (Int32, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int) -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_PKEY_CTX_new = sym("EVP_PKEY_CTX_new", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_PKEY_CTX_set_ec_paramgen_curve_nid = sym("EVP_PKEY_CTX_set_ec_paramgen_curve_nid", (@convention(c) (UnsafeMutableRawPointer?, Int32) -> Int32).self)
    _ckLib.ECDSA_size = sym("ECDSA_size", (@convention(c) (UnsafeRawPointer?) -> Int).self)
    _ckLib.EC_KEY_new_by_curve_name = sym("EC_KEY_new_by_curve_name", (@convention(c) (Int32) -> UnsafeMutableRawPointer?).self)
    _ckLib.EC_KEY_generate_key = sym("EC_KEY_generate_key", (@convention(c) (UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.EC_KEY_free = sym("EC_KEY_free", (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)
    _ckLib.EC_KEY_get0_private_key = sym("EC_KEY_get0_private_key", (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?).self)
    _ckLib.EC_KEY_get0_public_key = sym("EC_KEY_get0_public_key", (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?).self)
    _ckLib.EC_KEY_get0_group = sym("EC_KEY_get0_group", (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?).self)
    _ckLib.EC_KEY_set_private_key = sym("EC_KEY_set_private_key", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32).self)
    _ckLib.EC_KEY_set_public_key = sym("EC_KEY_set_public_key", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32).self)
    _ckLib.BN_bin2bn = sym("BN_bin2bn", (@convention(c) (UnsafePointer<UInt8>?, Int32, UnsafeMutableRawPointer?) -> UnsafeRawPointer?).self)
    _ckLib.BN_bn2bin = sym("BN_bn2bin", (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UInt8>?) -> Int32).self)
    _ckLib.EC_POINT_new = sym("EC_POINT_new", (@convention(c) (UnsafeRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.EC_POINT_free = sym("EC_POINT_free", (@convention(c) (UnsafeMutableRawPointer?) -> Void).self)
    _ckLib.EC_POINT_oct2point = sym("EC_POINT_oct2point", (@convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafePointer<UInt8>?, Int, UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.EC_POINT_point2oct = sym("EC_POINT_point2oct", (@convention(c) (UnsafeRawPointer?, UnsafeRawPointer?, Int32, UnsafeMutablePointer<UInt8>?, Int, UnsafeMutableRawPointer?) -> Int).self)
    _ckLib.EVP_PKEY_set1_EC_KEY = sym("EVP_PKEY_set1_EC_KEY", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32).self)
    _ckLib.EVP_PKEY_get1_EC_KEY = sym("EVP_PKEY_get1_EC_KEY", (@convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?).self)
    _ckLib.i2d_PrivateKey = sym("i2d_PrivateKey", (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?) -> Int32).self)
    _ckLib.d2i_PrivateKey = sym("d2i_PrivateKey", (@convention(c) (Int32, UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutablePointer<UnsafePointer<UInt8>?>?, Int) -> UnsafeMutableRawPointer?).self)
    _ckLib.i2d_PUBKEY = sym("i2d_PUBKEY", (@convention(c) (UnsafeRawPointer?, UnsafeMutablePointer<UnsafeMutablePointer<UInt8>?>?) -> Int32).self)
    _ckLib.d2i_PUBKEY = sym("d2i_PUBKEY", (@convention(c) (UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutablePointer<UnsafePointer<UInt8>?>?, Int) -> UnsafeMutableRawPointer?).self)
    _ckLib.BIO_new = sym("BIO_new", (@convention(c) (UnsafeRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.BIO_s_mem = sym("BIO_s_mem", (@convention(c) () -> UnsafeRawPointer?).self)
    _ckLib.BIO_new_mem_buf = sym("BIO_new_mem_buf", (@convention(c) (UnsafeRawPointer?, Int32) -> UnsafeMutableRawPointer?).self)
    _ckLib.BIO_ctrl = sym("BIO_ctrl", (@convention(c) (UnsafeMutableRawPointer?, Int32, Int, UnsafeMutableRawPointer?) -> Int).self)
    _ckLib.BIO_free = sym("BIO_free", (@convention(c) (UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.PEM_write_bio_PrivateKey = sym("PEM_write_bio_PrivateKey", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?, Int, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32).self)
    _ckLib.PEM_write_bio_PUBKEY = sym("PEM_write_bio_PUBKEY", (@convention(c) (UnsafeMutableRawPointer?, UnsafeRawPointer?) -> Int32).self)
    _ckLib.PEM_read_bio_PrivateKey = sym("PEM_read_bio_PrivateKey", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.PEM_read_bio_PUBKEY = sym("PEM_read_bio_PUBKEY", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.EVP_PKEY_get_base_id = sym("EVP_PKEY_get_base_id", (@convention(c) (UnsafeRawPointer?) -> Int32).self)
    _ckLib.EVP_PKEY_get_bits = sym("EVP_PKEY_get_bits", (@convention(c) (UnsafeRawPointer?) -> Int32).self)
    _ckLib.d2i_PKCS8PrivateKey_bio = sym("d2i_PKCS8PrivateKey_bio", (@convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer?).self)
    _ckLib.d2i_AutoPrivateKey = sym("d2i_AutoPrivateKey", (@convention(c) (UnsafeMutablePointer<UnsafeMutableRawPointer?>?, UnsafeMutablePointer<UnsafePointer<UInt8>?>?, Int) -> UnsafeMutableRawPointer?).self)
    _ckLib.ok = _ckLib.SHA256 != nil && _ckLib.SHA512 != nil
    return _ckLib
}

private func _hash(_ fn: ((@convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>))?, _ data: [UInt8], _ n: Int) -> [UInt8] {
    guard let fn = fn else { return [] }
    var out = [UInt8](repeating: 0, count: n)
    data.withUnsafeBufferPointer { p in
        _ = out.withUnsafeMutableBufferPointer { o in
            fn(p.baseAddress ?? UnsafePointer<UInt8>(bitPattern: 1)!, data.count, o.baseAddress!)
        }
    }
    return out
}

// ---- Digest protocol / hashes ---------------------------------------------
public protocol Digest: Hashable, Sequence where Element == UInt8 {
    static var byteCount: Int { get }
    var bytes: [UInt8] { get }
    func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R
}
extension Digest {
    public var description: String { return bytes.map { String(format: "%02x", $0) }.joined() }
    public func makeIterator() -> Array<UInt8>.Iterator { return bytes.makeIterator() }
    public static func == <D: Digest>(lhs: Self, rhs: D) -> Bool { return Array(lhs) == Array(rhs) }
}
public struct SHA256Digest: Digest {
    public static let byteCount = 32
    public let bytes: [UInt8]
    public init(_ bytes: [UInt8]) { self.bytes = bytes }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        return try bytes.withUnsafeBytes { try body($0) }
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
}
public struct SHA512Digest: Digest {
    public static let byteCount = 64
    public let bytes: [UInt8]
    public init(_ bytes: [UInt8]) { self.bytes = bytes }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        return try bytes.withUnsafeBytes { try body($0) }
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
}
public struct SHA384Digest: Digest {
    public static let byteCount = 48
    public let bytes: [UInt8]
    public init(_ bytes: [UInt8]) { self.bytes = bytes }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        return try bytes.withUnsafeBytes { try body($0) }
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
}
public protocol HashFunction: Sendable {
    static var blockByteCount: Int { get }
    associatedtype Digest: CryptoKit.Digest
    init()
    mutating func update(bufferPointer: UnsafeRawBufferPointer)
    func finalize() -> Self.Digest
}
extension HashFunction {
    public static func hash<D: Sequence>(data: D) -> Self.Digest where D.Element == UInt8 {
        var h = Self()
        h.update(data: data)
        return h.finalize()
    }
    public mutating func update<D: Sequence>(data: D) where D.Element == UInt8 {
        let bytes = Array(data)
        bytes.withUnsafeBytes { self.update(bufferPointer: $0) }
    }
}

public struct SHA256: HashFunction {
    public static let blockByteCount = 64
    public static let byteCount = 32
    public typealias Digest = SHA256Digest
    private var data: [UInt8] = []
    public init() {}
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) {
        data.append(contentsOf: bufferPointer)
    }
    public func finalize() -> SHA256Digest {
        let lib = _ckLoad()
        return SHA256Digest(_hash(lib.SHA256, data, 32))
    }
}
public struct SHA512: HashFunction {
    public static let blockByteCount = 128
    public static let byteCount = 64
    public typealias Digest = SHA512Digest
    private var data: [UInt8] = []
    public init() {}
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) {
        data.append(contentsOf: bufferPointer)
    }
    public func finalize() -> SHA512Digest {
        let lib = _ckLoad()
        return SHA512Digest(_hash(lib.SHA512, data, 64))
    }
}
public struct SHA384: HashFunction {
    public static let blockByteCount = 128
    public static let byteCount = 48
    public typealias Digest = SHA384Digest
    private var data: [UInt8] = []
    public init() {}
    public mutating func update(bufferPointer: UnsafeRawBufferPointer) {
        data.append(contentsOf: bufferPointer)
    }
    public func finalize() -> SHA384Digest {
        // SHA-384 = SHA-512 with a different IV; the host libcrypto has SHA384.
        let lib = _ckLoad()
        typealias Fn = @convention(c) (UnsafePointer<UInt8>, Int, UnsafeMutablePointer<UInt8>) -> UnsafeMutablePointer<UInt8>
        if let p = "SHA384".withCString({ _ckDlsym(lib.h, $0) }) {
            let fn = unsafeBitCast(p, to: Fn.self)
            return SHA384Digest(_hash(fn, data, 48))
        }
        return SHA384Digest([])
    }
}
public enum Insecure {
    public struct MD5Digest: Digest {
        public static let byteCount = 16
        public let bytes: [UInt8]
        public init(_ bytes: [UInt8]) { self.bytes = bytes }
        public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
            return try bytes.withUnsafeBytes { try body($0) }
        }
        public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    }
    public struct SHA1Digest: Digest {
        public static let byteCount = 20
        public let bytes: [UInt8]
        public init(_ bytes: [UInt8]) { self.bytes = bytes }
        public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
            return try bytes.withUnsafeBytes { try body($0) }
        }
        public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    }
    public struct MD5: HashFunction {
        public static let blockByteCount = 64
        public static let byteCount = 16
        public typealias Digest = MD5Digest
        private var data: [UInt8] = []
        public init() {}
        public mutating func update(bufferPointer: UnsafeRawBufferPointer) { data.append(contentsOf: bufferPointer) }
        public func finalize() -> MD5Digest {
            let lib = _ckLoad()
            return MD5Digest(_hash(lib.MD5, data, 16))
        }
    }
    public struct SHA1: HashFunction {
        public static let blockByteCount = 64
        public static let byteCount = 20
        public typealias Digest = SHA1Digest
        private var data: [UInt8] = []
        public init() {}
        public mutating func update(bufferPointer: UnsafeRawBufferPointer) { data.append(contentsOf: bufferPointer) }
        public func finalize() -> SHA1Digest {
            let lib = _ckLoad()
            return SHA1Digest(_hash(lib.SHA1, data, 20))
        }
    }
}

// ---- SymmetricKey ---------------------------------------------------------
public struct SymmetricKeySize: Sendable {
    public let bitCount: Int
    public init(bitCount: Int) { self.bitCount = bitCount }
    public static var bits128: SymmetricKeySize { return SymmetricKeySize(bitCount: 128) }
    public static var bits192: SymmetricKeySize { return SymmetricKeySize(bitCount: 192) }
    public static var bits256: SymmetricKeySize { return SymmetricKeySize(bitCount: 256) }
}
public struct SymmetricKey: Equatable, Sendable {
    public let bytes: [UInt8]
    public init<D: Sequence>(data: D) where D.Element == UInt8 { self.bytes = Array(data) }
    public init(_ bytes: [UInt8]) { self.bytes = bytes }
    public init(size: SymmetricKeySize) {
        var b = [UInt8](repeating: 0, count: size.bitCount / 8)
        // deterministic-ish: read /dev/urandom via Foundation's random source
        let r = SystemRandomNumberGenerator()
        var g = r
        for i in 0..<b.count { b[i] = UInt8.random(in: 0...255, using: &g) }
        self.bytes = b
    }
    public var bitCount: Int { return bytes.count * 8 }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        return try bytes.withUnsafeBytes { try body($0) }
    }
    public static func == (lhs: SymmetricKey, rhs: SymmetricKey) -> Bool { return lhs.bytes == rhs.bytes }
}

// ---- HMAC -----------------------------------------------------------------
public protocol MessageAuthenticationCode: CustomStringConvertible, Hashable, Sequence where Element == UInt8 {
    var byteCount: Int { get }
}
extension MessageAuthenticationCode {
    public var description: String { return Array(self).map { String(format: "%02x", $0) }.joined() }
}
public struct HashedAuthenticationCode<H: HashFunction>: MessageAuthenticationCode {
    public let bytes: [UInt8]
    public init(_ bytes: [UInt8]) { self.bytes = bytes }
    public var byteCount: Int { return bytes.count }
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        return try bytes.withUnsafeBytes { try body($0) }
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(bytes) }
    public func makeIterator() -> Array<UInt8>.Iterator { return bytes.makeIterator() }
    public static func == (a: HashedAuthenticationCode, b: HashedAuthenticationCode) -> Bool { return a.bytes == b.bytes }
}
public struct HMAC<H: HashFunction> {
    public typealias Key = SymmetricKey
    public typealias MAC = HashedAuthenticationCode<H>
    private let key: [UInt8]
    private var data: [UInt8] = []
    public init(key: SymmetricKey) { self.key = key.bytes }
    public mutating func update<D: Sequence>(data: D) where D.Element == UInt8 {
        self.data.append(contentsOf: data)
    }
    public func finalize() -> MAC {
        let lib = _ckLoad()
        let md: UnsafeRawPointer? = {
            if H.self == SHA256.self { return lib.EVP_sha256?() }
            if H.self == SHA512.self { return lib.EVP_sha512?() }
            if H.self == SHA384.self { return lib.EVP_sha384?() }
            if H.self == Insecure.MD5.self { return lib.EVP_md5?() }
            if H.self == Insecure.SHA1.self { return lib.EVP_sha1?() }
            return lib.EVP_sha256?()
        }()
        let digestLen = H.Digest.byteCount
        guard let HMAC = lib.HMAC, let md = md else { return MAC([]) }
        var out = [UInt8](repeating: 0, count: digestLen)
        var outLen: UInt32 = 0
        key.withUnsafeBufferPointer { kp in
            data.withUnsafeBufferPointer { dp in
                _ = HMAC(md, kp.baseAddress, key.count, dp.baseAddress, data.count, &out, &outLen)
            }
        }
        return MAC(Array(out.prefix(Int(outLen))))
    }
    public static func authenticationCode<D: Sequence>(for data: D, using key: SymmetricKey) -> MAC where D.Element == UInt8 {
        var h = HMAC(key: key)
        h.update(data: data)
        return h.finalize()
    }
    public static func isValidAuthenticationCode<D: Sequence>(_ mac: MAC, authenticating authenticatedData: D, using key: SymmetricKey) -> Bool where D.Element == UInt8 {
        return mac.bytes == HMAC.authenticationCode(for: authenticatedData, using: key).bytes
    }
    public static func isValidAuthenticationCode<C: Sequence, D: Sequence>(_ mac: C, authenticating authenticatedData: D, using key: SymmetricKey) -> Bool where C.Element == UInt8, D.Element == UInt8 {
        return Array(mac) == HMAC.authenticationCode(for: authenticatedData, using: key).bytes
    }
}

// ---- AES.GCM --------------------------------------------------------------
public enum AES {
    public enum GCM {
        public struct Nonce: Sequence, Sendable {
            public let bytes: [UInt8]
            public init() {
                let r = SystemRandomNumberGenerator()
                var g = r
                self.bytes = (0..<12).map { _ in UInt8.random(in: 0...255, using: &g) }
            }
            public init<D: Sequence>(data: D) where D.Element == UInt8 {
                self.bytes = Array(Array(data).prefix(12))
            }
            public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
                return try bytes.withUnsafeBytes { try body($0) }
            }
            public func makeIterator() -> Array<UInt8>.Iterator { return bytes.makeIterator() }
        }
        public struct SealedBox: Sendable {
            public let nonce: Nonce
            public let ciphertext: Data
            public let tag: Data
            public init<C: Sequence, T: Sequence>(nonce: Nonce, ciphertext: C, tag: T) throws where C.Element == UInt8, T.Element == UInt8 {
                self.nonce = nonce; self.ciphertext = Data(Array(ciphertext)); self.tag = Data(Array(tag))
            }
            public init<D: Sequence>(combined: D) throws where D.Element == UInt8 {
                let all = Array(combined)
                if all.count < 28 { throw CryptoKitError.incorrectParameterSize }
                self.nonce = Nonce(data: all[0..<12])
                self.tag = Data(all[(all.count - 16)...])
                self.ciphertext = Data(all[12..<(all.count - 16)])
            }
            public var combined: Data? {
                return Data(nonce.bytes + Array(ciphertext) + Array(tag))
            }
        }
        /// Encrypt or decrypt with AES-GCM via OpenSSL EVP.  `tag` is an input
        /// for decrypt and an output for encrypt.
        private static func run(_ key: SymmetricKey, _ nonce: Nonce, _ aad: [UInt8], _ input: [UInt8], encrypt: Bool, tag: inout [UInt8]) -> [UInt8]? {
            let lib = _ckLoad()
            guard let newCtx = lib.EVP_CIPHER_CTX_new, let freeCtx = lib.EVP_CIPHER_CTX_free,
                  let aes = (key.bytes.count == 32 ? lib.EVP_aes_256_gcm : lib.EVP_aes_128_gcm),
                  let initFn = (encrypt ? lib.EVP_EncryptInit_ex : lib.EVP_DecryptInit_ex),
                  let updFn = (encrypt ? lib.EVP_EncryptUpdate : lib.EVP_DecryptUpdate),
                  let finalFn = (encrypt ? lib.EVP_EncryptFinal_ex : lib.EVP_DecryptFinal_ex),
                  let ctrl = lib.EVP_CIPHER_CTX_ctrl else { return nil }
            guard let ctx = newCtx() else { return nil }
            defer { freeCtx(ctx) }
            guard initFn(ctx, aes(), nil, nil, nil) == 1 else { return nil }
            guard ctrl(ctx, 0x9 /* EVP_CTRL_GCM_SET_IVLEN */, Int32(nonce.bytes.count), nil) == 1 else { return nil }
            var keyBytes = key.bytes
            var nonceBytes = nonce.bytes
            guard initFn(ctx, nil, nil, &nonceBytes, &keyBytes) == 1 else { return nil }
            if !aad.isEmpty {
                var aadCopy = aad
                var outLen: Int32 = 0
                guard updFn(ctx, nil, &outLen, &aadCopy, Int32(aad.count)) == 1 else { return nil }
            }
            if !encrypt {
                var tagCopy = tag
                guard tagCopy.count == 16, ctrl(ctx, 0x11 /* EVP_CTRL_GCM_SET_TAG */, 16, &tagCopy) == 1 else { return nil }
            }
            var out = [UInt8](repeating: 0, count: input.count + 16)
            var len: Int32 = 0
            var inCopy = input
            guard updFn(ctx, &out, &len, &inCopy, Int32(input.count)) == 1 else { return nil }
            var finLen: Int32 = 0
            let ok = out.withUnsafeMutableBufferPointer { ob -> Bool in
                finalFn(ctx, ob.baseAddress! + Int(len), &finLen) == 1
            }
            guard ok else { return nil }
            if encrypt {
                var t = [UInt8](repeating: 0, count: 16)
                guard ctrl(ctx, 0x10 /* EVP_CTRL_GCM_GET_TAG */, 16, &t) == 1 else { return nil }
                tag = t
            }
            return Array(out.prefix(Int(len) + Int(finLen)))
        }
        public static func seal<Plaintext: Sequence>(_ message: Plaintext, using key: SymmetricKey, nonce: Nonce? = nil) throws -> SealedBox where Plaintext.Element == UInt8 {
            let n = nonce ?? Nonce()
            var tag = [UInt8](repeating: 0, count: 16)
            guard let out = run(key, n, [], Array(message), encrypt: true, tag: &tag) else { throw CryptoKitError.underlyingCoreCryptoError(error: -1) }
            return try SealedBox(nonce: n, ciphertext: out, tag: tag)
        }
        public static func seal<Plaintext: Sequence, AuthenticatedData: Sequence>(_ message: Plaintext, using key: SymmetricKey, nonce: Nonce? = nil, authenticating authenticatedData: AuthenticatedData) throws -> SealedBox where Plaintext.Element == UInt8, AuthenticatedData.Element == UInt8 {
            let n = nonce ?? Nonce()
            var tag = [UInt8](repeating: 0, count: 16)
            guard let out = run(key, n, Array(authenticatedData), Array(message), encrypt: true, tag: &tag) else { throw CryptoKitError.underlyingCoreCryptoError(error: -1) }
            return try SealedBox(nonce: n, ciphertext: out, tag: tag)
        }
        public static func open(_ sealedBox: SealedBox, using key: SymmetricKey) throws -> Data {
            return try open(sealedBox, using: key, authenticating: [UInt8]())
        }
        public static func open<AuthenticatedData: Sequence>(_ sealedBox: SealedBox, using key: SymmetricKey, authenticating authenticatedData: AuthenticatedData) throws -> Data where AuthenticatedData.Element == UInt8 {
            var tag = Array(sealedBox.tag)
            guard let out = run(key, sealedBox.nonce, Array(authenticatedData), Array(sealedBox.ciphertext), encrypt: false, tag: &tag) else { throw CryptoKitError.authenticationFailure }
            return Data(out)
        }
    }
}
public enum CryptoKitError: Error, Equatable, Hashable {
    case incorrectKeySize
    case incorrectParameterSize
    case authenticationFailure
    case underlyingCoreCryptoError(error: Int32)
    case wrapFailure
    case unwrapFailure
    case invalidParameter
}


// ---- ECDSA helpers (P-256) -------------------------------------------------
nonisolated(unsafe) private var _ckP256NID: Int32 = 415

private func _ckECPublicBytes(_ ec: UnsafeMutableRawPointer?, _ lib: CKLib) -> [UInt8] {
    guard let ec = ec, let grp = lib.EC_KEY_get0_group?(ec), let pub = lib.EC_KEY_get0_public_key?(ec),
          let oct = lib.EC_POINT_point2oct else { return [] }
    var buf = [UInt8](repeating: 0, count: 65)
    let n = oct(grp, pub, 4 /* POINT_CONVERSION_UNCOMPRESSED */, &buf, 65, nil)
    return n == 65 ? buf : []
}

private func _ckECPrivateBytes(_ ec: UnsafeMutableRawPointer?, _ lib: CKLib) -> [UInt8] {
    guard let ec = ec, let priv = lib.EC_KEY_get0_private_key?(ec), let bin = lib.BN_bn2bin else { return [] }
    var buf = [UInt8](repeating: 0, count: 32)
    let n = Int(bin(priv, &buf))
    if n == 32 { return buf }
    // left-pad to 32 bytes
    var out = [UInt8](repeating: 0, count: 32)
    if n > 0 && n <= 32 { for i in 0..<n { out[32 - n + i] = buf[i] } }
    return out
}

/// Build an EC_KEY for P-256 from raw private bytes (32) or raw public bytes
/// (x963 65 or raw 64) using OpenSSL; returns nil on failure.
private func _ckECKeyFromRaw(_ lib: CKLib, priv: [UInt8]? = nil, pub: [UInt8]? = nil) -> UnsafeMutableRawPointer? {
    guard let newKey = lib.EC_KEY_new_by_curve_name, let ec = newKey(_ckP256NID) else { return nil }
    if let p = priv, p.count == 32 {
        guard let bn = lib.BN_bin2bn?(p, 32, nil), lib.EC_KEY_set_private_key?(ec, bn) == 1 else { lib.EC_KEY_free?(ec); return nil }
        // derive public point from private scalar
        guard let grp = lib.EC_KEY_get0_group?(ec), let pt = lib.EC_POINT_new?(grp) else { lib.EC_KEY_free?(ec); return nil }
        defer { lib.EC_POINT_free?(pt) }
        // EC_POINT_mul(group, r, n, q, m, ctx) — need the symbol; fall back to
        // public key bytes being supplied by the caller when absent.
        if let pb = pub {
            if lib.EC_POINT_oct2point?(grp, pt, pb, pb.count, nil) == 1 {
                _ = lib.EC_KEY_set_public_key?(ec, pt)
            }
        }
        return ec
    }
    if let pb = pub {
        var x963 = pb
        if pb.count == 64 { x963 = [0x04] + pb }
        guard let grp = lib.EC_KEY_get0_group?(ec), let pt = lib.EC_POINT_new?(grp) else { lib.EC_KEY_free?(ec); return nil }
        defer { lib.EC_POINT_free?(pt) }
        guard lib.EC_POINT_oct2point?(grp, pt, x963, x963.count, nil) == 1 else { lib.EC_KEY_free?(ec); return nil }
        guard lib.EC_KEY_set_public_key?(ec, pt) == 1 else { lib.EC_KEY_free?(ec); return nil }
        return ec
    }
    lib.EC_KEY_free?(ec)
    return nil
}

private func _ckP256Sign(_ lib: CKLib, _ ec: UnsafeMutableRawPointer, _ message: [UInt8]) -> [UInt8]? {
    guard let pkey = lib.EVP_PKEY_new?(), let set1 = lib.EVP_PKEY_set1_EC_KEY, set1(pkey, ec) == 1,
          let mctx = lib.EVP_MD_CTX_new?(), let shaFn = lib.EVP_sha256, let initFn = lib.EVP_DigestSignInit,
          let signFn = lib.EVP_DigestSign else { return nil }
    defer { lib.EVP_PKEY_free?(pkey); lib.EVP_MD_CTX_free?(mctx) }
    guard let sha = shaFn() else { return nil }
    guard initFn(mctx, nil, sha, nil, pkey) == 1 else { return nil }
    var sl = 0
    guard signFn(mctx, nil, &sl, message, message.count) == 1, sl > 0 else { return nil }
    var sig = [UInt8](repeating: 0, count: sl)
    guard signFn(mctx, &sig, &sl, message, message.count) == 1 else { return nil }
    return Array(sig.prefix(sl))
}
private func _ckP256Verify(_ lib: CKLib, _ ec: UnsafeMutableRawPointer, _ message: [UInt8], _ signature: [UInt8]) -> Bool {
    guard let pkey = lib.EVP_PKEY_new?(), let set1 = lib.EVP_PKEY_set1_EC_KEY, set1(pkey, ec) == 1,
          let mctx = lib.EVP_MD_CTX_new?(), let shaFn = lib.EVP_sha256, let initFn = lib.EVP_DigestVerifyInit,
          let verifyFn = lib.EVP_DigestVerify else { return false }
    defer { lib.EVP_PKEY_free?(pkey); lib.EVP_MD_CTX_free?(mctx) }
    guard let sha = shaFn() else { return false }
    guard initFn(mctx, nil, sha, nil, pkey) == 1 else { return false }
    return verifyFn(mctx, signature, signature.count, message, message.count) == 1
}

// DER <-> raw (r||s) for P-256 ECDSA signatures.
private func _ckDerToRaw(_ der: [UInt8]) -> [UInt8]? {
    // 30 len 02 rlen r 02 slen s
    guard der.count > 8, der[0] == 0x30 else { return nil }
    var i = 2
    if der[1] & 0x80 != 0 { i += Int(der[1] & 0x7f) }
    func readInt() -> [UInt8]? {
        guard i + 2 <= der.count, der[i] == 0x02 else { return nil }
        let l = Int(der[i + 1]); i += 2
        guard i + l <= der.count else { return nil }
        var b = Array(der[i..<(i + l)]); i += l
        while b.count > 1 && b[0] == 0 { b.removeFirst() }
        return b
    }
    guard let r0 = readInt(), let s0 = readInt() else { return nil }
    var out = [UInt8](repeating: 0, count: 64)
    if r0.count <= 32 { for k in 0..<r0.count { out[32 - r0.count + k] = r0[k] } }
    if s0.count <= 32 { for k in 0..<s0.count { out[64 - s0.count + k] = s0[k] } }
    return out
}
private func _ckRawToDer(_ raw: [UInt8]) -> [UInt8]? {
    guard raw.count == 64 else { return nil }
    func enc(_ b: ArraySlice<UInt8>) -> [UInt8] {
        var v = Array(b)
        while v.count > 1 && v[0] == 0 { v.removeFirst() }
        if let f = v.first, f & 0x80 != 0 { v.insert(0, at: 0) }
        return [0x02, UInt8(v.count)] + v
    }
    let r = enc(raw[0..<32]), s = enc(raw[32..<64])
    let body = r + s
    return [0x30, UInt8(body.count)] + body
}

private func _ckReadPKCS8(_ lib: CKLib, _ bio: UnsafeMutableRawPointer) -> UnsafeMutableRawPointer? {
    return lib.d2i_PKCS8PrivateKey_bio?(bio, nil, nil, nil)
}

// ---- P256 / P384 / P521 / Curve25519 namespaces ---------------------------
public enum P256 {
    public enum Signing {
        public struct ECDSASignature: Sendable, Equatable {
            public let rawRepresentation: Data
            public init<D: Sequence>(rawRepresentation: D) throws where D.Element == UInt8 {
                let b = Array(rawRepresentation)
                guard b.count == 64 else { throw CryptoKitError.incorrectParameterSize }
                self.rawRepresentation = Data(b)
            }
            public init<D: Sequence>(derRepresentation: D) throws where D.Element == UInt8 {
                guard let raw = _ckDerToRaw(Array(derRepresentation)) else { throw CryptoKitError.invalidParameter }
                self.rawRepresentation = Data(raw)
            }
            public var derRepresentation: Data {
                return Data(_ckRawToDer(Array(rawRepresentation)) ?? [])
            }
            public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
                return try rawRepresentation.withUnsafeBytes { try body($0) }
            }
        }
        public struct PublicKey: Sendable, Equatable {
            public let x963: [UInt8]   // 65-byte uncompressed point (0x04 || X || Y)
            public init<D: Sequence>(rawRepresentation: D) throws where D.Element == UInt8 {
                let b = Array(rawRepresentation)
                if b.count == 65 && b[0] == 0x04 { self.x963 = b }
                else if b.count == 64 { self.x963 = [0x04] + b }
                else { throw CryptoKitError.incorrectParameterSize }
            }
            public init<Bytes: Sequence>(x963Representation: Bytes) throws where Bytes.Element == UInt8 {
                let b = Array(x963Representation)
                guard b.count == 65, b[0] == 0x04 else { throw CryptoKitError.incorrectParameterSize }
                self.x963 = b
            }
            public var rawRepresentation: Data { return Data(x963.dropFirst()) }
            public var x963Representation: Data { return Data(x963) }
            public var derRepresentation: Data {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, pub: x963), let pkey = lib.EVP_PKEY_new?(), lib.EVP_PKEY_set1_EC_KEY?(pkey, ec) == 1 else { return Data() }
                defer { lib.EVP_PKEY_free?(pkey); lib.EC_KEY_free?(ec) }
                guard let i2d = lib.i2d_PUBKEY else { return Data() }
                var out: UnsafeMutablePointer<UInt8>? = nil
                let n = i2d(pkey, &out)
                guard n > 0, let p = out else { return Data() }
                let d = Data(bytes: p, count: Int(n))
                return d
            }
            public var pemRepresentation: String {
                let der = Array(derRepresentation)
                let b64 = Data(der).base64EncodedString()
                var s = "-----BEGIN PUBLIC KEY-----\n"
                var i = b64.startIndex
                while i < b64.endIndex {
                    let e = b64.index(i, offsetBy: 64, limitedBy: b64.endIndex) ?? b64.endIndex
                    s += b64[i..<e] + "\n"; i = e
                }
                return s + "-----END PUBLIC KEY-----\n"
            }
            public func isValidSignature<D: Sequence>(_ signature: ECDSASignature, for data: D) -> Bool where D.Element == UInt8 {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, pub: x963) else { return false }
                defer { lib.EC_KEY_free?(ec) }
                guard let der = _ckRawToDer(Array(signature.rawRepresentation)) else { return false }
                return _ckP256Verify(lib, ec, Array(data), der)
            }
            public func isValidSignature<D: Digest>(_ signature: ECDSASignature, for digest: D) -> Bool {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, pub: x963), let pkey = lib.EVP_PKEY_new?(), lib.EVP_PKEY_set1_EC_KEY?(pkey, ec) == 1,
                      let mctx = lib.EVP_MD_CTX_new?(), let initFn = lib.EVP_DigestVerifyInit, let verifyFn = lib.EVP_DigestVerify else { return false }
                defer { lib.EVP_PKEY_free?(pkey); lib.EC_KEY_free?(ec); lib.EVP_MD_CTX_free?(mctx) }
                guard initFn(mctx, nil, nil, nil, pkey) == 1 else { return false }
                let d = Array(digest)
                let der = Array(signature.derRepresentation)
                return verifyFn(mctx, der, der.count, d, d.count) == 1
            }
        }
        public struct PrivateKey: Sendable, Equatable {
            public let raw: [UInt8]     // 32-byte scalar
            public let pub: [UInt8]     // 65-byte x963 point
            public init(compactRepresentable: Bool = true) {
                let lib = _ckLoad()
                guard let newKey = lib.EC_KEY_new_by_curve_name, let ec = newKey(_ckP256NID), lib.EC_KEY_generate_key?(ec) == 1 else {
                    self.raw = []; self.pub = []; return
                }
                defer { lib.EC_KEY_free?(ec) }
                self.raw = _ckECPrivateBytes(ec, lib)
                self.pub = _ckECPublicBytes(ec, lib)
            }
            public init<Bytes: Sequence>(rawRepresentation: Bytes) throws where Bytes.Element == UInt8 {
                let b = Array(rawRepresentation)
                guard b.count == 32 else { throw CryptoKitError.incorrectParameterSize }
                self.raw = b
                self.pub = P256.Signing.PrivateKey.derivePublic(b) ?? []
            }
            public init<Bytes: Sequence>(x963Representation: Bytes) throws where Bytes.Element == UInt8 {
                let b = Array(x963Representation)
                // x963 private = 0x04 || X || Y || priv(32) (97 bytes) or 32-byte scalar
                if b.count == 32 { self.raw = b; self.pub = P256.Signing.PrivateKey.derivePublic(b) ?? [] }
                else if b.count == 97 { self.raw = Array(b[65...]); self.pub = Array(b[0..<65]) }
                else { throw CryptoKitError.incorrectParameterSize }
            }
            public init<Bytes: RandomAccessCollection>(derRepresentation: Bytes) throws where Bytes.Element == UInt8 {
                let lib = _ckLoad()
                let der = Array(derRepresentation)
                // d2i_PrivateKey(0, …) cannot infer the key type; d2i_AutoPrivateKey does.
                var p = der.withUnsafeBufferPointer { $0.baseAddress }
                let pk: UnsafeMutableRawPointer?
                if let auto = lib.d2i_AutoPrivateKey {
                    pk = auto(nil, &p, der.count)
                } else {
                    pk = lib.d2i_PrivateKey?(0, nil, &p, der.count)
                }
                guard let pkey = pk, let ec0 = lib.EVP_PKEY_get1_EC_KEY?(pkey) else {
                    throw CryptoKitError.invalidParameter
                }
                defer { lib.EVP_PKEY_free?(pkey); lib.EC_KEY_free?(ec0 as? UnsafeMutableRawPointer) }
                let ec: UnsafeMutableRawPointer = UnsafeMutableRawPointer(mutating: ec0)
                let rawBytes = _ckECPrivateBytes(ec, lib)
                var pubBytes = _ckECPublicBytes(ec, lib)
                if pubBytes.count != 65 { pubBytes = P256.Signing.PrivateKey.derivePublic(rawBytes) ?? [] }
                self.raw = rawBytes
                self.pub = pubBytes
            }
            public init(pemRepresentation: String) throws {
                let lib = _ckLoad()
                let pem = Array(pemRepresentation.utf8)
                // PEM_read_bio_PrivateKey handles "BEGIN PRIVATE KEY" only with a
                // password callback; use the PKCS#8 reader on a fresh BIO for it.
                // PKCS#8 PEM ("BEGIN PRIVATE KEY") via d2i_PKCS8PrivateKey_bio;
                // "BEGIN EC PRIVATE KEY" (SEC1) via PEM_read_bio_PrivateKey.
                var pkey: UnsafeMutableRawPointer? = nil
                var bio: UnsafeMutableRawPointer? = nil
                if let b = lib.BIO_new_mem_buf?(pem, Int32(pem.count)) {
                    bio = b
                    pkey = lib.PEM_read_bio_PrivateKey?(b, nil, nil, nil)
                    if pkey == nil {
                        lib.BIO_free?(b)
                        bio = lib.BIO_new_mem_buf?(pem, Int32(pem.count))
                        if let b2 = bio { pkey = _ckReadPKCS8(lib, b2) }
                    }
                }
                guard let pkey = pkey else { throw CryptoKitError.invalidParameter }
                defer { if let b = bio { lib.BIO_free?(b) }; lib.EVP_PKEY_free?(pkey) }
                guard let ec0 = lib.EVP_PKEY_get1_EC_KEY?(pkey) else { throw CryptoKitError.invalidParameter }
                defer { lib.EC_KEY_free?(ec0 as? UnsafeMutableRawPointer) }
                let ec: UnsafeMutableRawPointer = UnsafeMutableRawPointer(mutating: ec0)
                let rawBytes = _ckECPrivateBytes(ec, lib)
                var pubBytes = _ckECPublicBytes(ec, lib)
                if pubBytes.count != 65 { pubBytes = P256.Signing.PrivateKey.derivePublic(rawBytes) ?? [] }
                self.raw = rawBytes
                self.pub = pubBytes
            }
            private static func derivePublic(_ raw: [UInt8]) -> [UInt8]? {
                let lib = _ckLoad()
                // EC_POINT_mul via the EVP_PKEY_CTX? Use OpenSSL's EC_POINT_mul directly.
                guard let newKey = lib.EC_KEY_new_by_curve_name, let ec = newKey(_ckP256NID) else { return nil }
                defer { lib.EC_KEY_free?(ec) }
                guard let bn = lib.BN_bin2bn?(raw, 32, nil), lib.EC_KEY_set_private_key?(ec, bn) == 1 else { return nil }
                guard let grp = lib.EC_KEY_get0_group?(ec), let pt = lib.EC_POINT_new?(grp) else { return nil }
                defer { lib.EC_POINT_free?(pt) }
                typealias MulFn = @convention(c) (UnsafeRawPointer?, UnsafeMutableRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeRawPointer?, UnsafeMutableRawPointer?) -> Int32
                guard let mp = "EC_POINT_mul".withCString({ _ckDlsym(lib.h, $0) }) else { return nil }
                let mul = unsafeBitCast(mp, to: MulFn.self)
                guard mul(grp, pt, bn, nil, nil, nil) == 1, lib.EC_KEY_set_public_key?(ec, pt) == 1 else { return nil }
                return _ckECPublicBytes(ec, lib)
            }
            public var publicKey: PublicKey {
                // `pub` is 65-byte x963 (0x04||X||Y); if a key was imported
                // without a derived point, derive it from the private scalar.
                var p = pub
                if p.count != 65 {
                    p = P256.Signing.PrivateKey.derivePublic(raw) ?? []
                }
                if p.count != 65 { p = [0x04] + [UInt8](repeating: 0, count: 64) }
                return (try? PublicKey(x963Representation: p)) ?? (try! PublicKey(x963Representation: [0x04] + [UInt8](repeating: 0, count: 64)))
            }
            public var rawRepresentation: Data { return Data(raw) }
            public var x963Representation: Data { return Data(pub + raw) }
            public var derRepresentation: Data {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, priv: raw, pub: pub), let pkey = lib.EVP_PKEY_new?(), lib.EVP_PKEY_set1_EC_KEY?(pkey, ec) == 1 else { return Data() }
                defer { lib.EVP_PKEY_free?(pkey); lib.EC_KEY_free?(ec) }
                guard let i2d = lib.i2d_PrivateKey else { return Data() }
                var out: UnsafeMutablePointer<UInt8>? = nil
                let n = i2d(pkey, &out)
                guard n > 0, let p = out else { return Data() }
                return Data(bytes: p, count: Int(n))
            }
            public var pemRepresentation: String {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, priv: raw, pub: pub), let pkey = lib.EVP_PKEY_new?(), lib.EVP_PKEY_set1_EC_KEY?(pkey, ec) == 1 else { return "" }
                defer { lib.EVP_PKEY_free?(pkey); lib.EC_KEY_free?(ec) }
                guard let bio = lib.BIO_new?(lib.BIO_s_mem?()), let w = lib.PEM_write_bio_PrivateKey else { return "" }
                defer { lib.BIO_free?(bio) }
                guard w(bio, pkey, nil, nil, 0, nil, nil) == 1 else { return "" }
                var p: UnsafeMutableRawPointer? = nil
                let n = lib.BIO_ctrl?(bio, 3 /* BIO_CTRL_INFO */, 0, &p)
                guard let ptr = p, let len = n, len > 0 else { return "" }
                return String(decoding: UnsafeRawBufferPointer(start: ptr, count: len), as: UTF8.self)
            }
            public func signature<D: Sequence>(for data: D) throws -> ECDSASignature where D.Element == UInt8 {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, priv: raw, pub: pub), let der = _ckP256Sign(lib, ec, Array(data)) else {
                    throw CryptoKitError.invalidParameter
                }
                defer { lib.EC_KEY_free?(ec) }
                guard let rawSig = _ckDerToRaw(der) else { throw CryptoKitError.invalidParameter }
                return try ECDSASignature(rawRepresentation: rawSig)
            }
            public func signature<D: Digest>(for digest: D) throws -> ECDSASignature {
                let lib = _ckLoad()
                guard let ec = _ckECKeyFromRaw(lib, priv: raw, pub: pub), let pkey = lib.EVP_PKEY_new?(), lib.EVP_PKEY_set1_EC_KEY?(pkey, ec) == 1,
                      let mctx = lib.EVP_MD_CTX_new?(), let initFn = lib.EVP_DigestSignInit, let signFn = lib.EVP_DigestSign else {
                    throw CryptoKitError.invalidParameter
                }
                defer { lib.EVP_PKEY_free?(pkey); lib.EC_KEY_free?(ec); lib.EVP_MD_CTX_free?(mctx) }
                guard initFn(mctx, nil, nil, nil, pkey) == 1 else { throw CryptoKitError.invalidParameter }
                let d = Array(digest)
                var sl = 0
                guard signFn(mctx, nil, &sl, d, d.count) == 1, sl > 0 else { throw CryptoKitError.invalidParameter }
                var der = [UInt8](repeating: 0, count: sl)
                guard signFn(mctx, &der, &sl, d, d.count) == 1, let rawSig = _ckDerToRaw(Array(der.prefix(sl))) else { throw CryptoKitError.invalidParameter }
                return try ECDSASignature(rawRepresentation: rawSig)
            }
        }
    }
}
public enum P384 { public enum Signing { public struct PrivateKey {} ; public struct PublicKey {} ; public struct ECDSASignature {} } }
public enum P521 { public enum Signing { public struct PrivateKey {} ; public struct PublicKey {} ; public struct ECDSASignature {} } }
public enum Curve25519 {
    public enum Signing {
        public struct PrivateKey: Sendable { public init() {} ; public var publicKey: PublicKey { PublicKey() } ; public var rawRepresentation: Data { Data() } }
        public struct PublicKey: Sendable { public var rawRepresentation: Data { Data() } }
    }
}
