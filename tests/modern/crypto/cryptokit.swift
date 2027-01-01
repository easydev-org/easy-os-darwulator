// P3.3 crypto gate: CryptoKit shim (SHA256/SHA512/MD5, HMAC-SHA256, AES-GCM
// seal/open + tamper detection, P-256 ECDSA sign/verify, PEM/DER round trip).
import Foundation
import CryptoKit

@main
struct CryptoKitProbe {
    static func main() {
        let sha256 = SHA256.hash(data: Array("abc".utf8))
        let sha512 = SHA512.hash(data: Array("abc".utf8))
        let md5 = Insecure.MD5.hash(data: Array("abc".utf8))
        print("ck=hash=\(sha256.description) sha512=\(sha512.description.prefix(16)) md5=\(md5.description)")

        let key = SymmetricKey(data: Array("0123456789abcdef0123456789abcdef".utf8))
        let mac = HMAC<SHA256>.authenticationCode(for: Array("hello".utf8), using: key)
        let macOK = HMAC<SHA256>.isValidAuthenticationCode(mac, authenticating: Array("hello".utf8), using: key)
        print("ck=hmac=\(mac.description) valid=\(macOK)")

        let nonce = try! AES.GCM.Nonce(data: Array(repeating: UInt8(0), count: 12))
        let sealed = try! AES.GCM.seal(Array("secret message".utf8), using: key, nonce: nonce)
        let opened = try! AES.GCM.open(sealed, using: key)
        var tampered = Data(sealed.ciphertext); tampered[tampered.startIndex] ^= 1
        let bad = try! AES.GCM.SealedBox(nonce: nonce, ciphertext: Array(tampered), tag: Array(sealed.tag))
        var failed = false
        do { _ = try AES.GCM.open(bad, using: key) } catch { failed = true }
        print("ck=aes=ct=\(sealed.ciphertext.count) tag=\(sealed.tag.count) open=\(String(decoding: opened, as: UTF8.self)) tamper=\(failed)")

        let priv = P256.Signing.PrivateKey()
        let sig = try! priv.signature(for: Array("message".utf8))
        let ok = priv.publicKey.isValidSignature(sig, for: Array("message".utf8))
        let badSig = priv.publicKey.isValidSignature(sig, for: Array("messagf".utf8))
        let pem = priv.pemRepresentation
        let priv2 = try! P256.Signing.PrivateKey(pemRepresentation: pem)
        let der = priv.derRepresentation
        let priv3 = try! P256.Signing.PrivateKey(derRepresentation: Array(der))
        print("ck=p256=raw=\(priv.rawRepresentation.count) pub=\(priv.publicKey.x963Representation.count) sig=\(sig.rawRepresentation.count) ok=\(ok) bad=\(badSig) pem=\(priv2.rawRepresentation == priv.rawRepresentation) der=\(priv3.rawRepresentation == priv.rawRepresentation)")
        print("CRYPTOKIT_PROBE_DONE")
    }
}
