// Worked answers for quiz 13: Crypto and security
//
// There is often more than one good answer. If the checks pass, yours is fine.

import CryptoKit
import Foundation
import Security

// 1. Turn bytes into lower-case hex, two digits a byte. (Lesson 158)
func hex(_ bytes: some Sequence<UInt8>) -> String {
    bytes.map { String(format: "%02x", $0) }.joined()
}

// 2. Return the SHA256 digest of the text's UTF-8 bytes, in hex. (Lesson 158)
func sha256Hex(_ text: String) -> String {
    hex(SHA256.hash(data: Data(text.utf8)))
}

// 3. Return the SHA256 digest, in hex, of all the parts joined together, but
// feed them to a hasher one at a time instead of joining them. (Lesson 158)
func sha256Hex(parts: [String]) -> String {
    var hasher = SHA256()
    for part in parts {
        hasher.update(data: Data(part.utf8))
    }
    return hex(hasher.finalize())
}

// 4. Return the MD5 digest of the text in hex. (MD5 is broken; it is still
// used as a checksum.) (Lesson 158)
func md5Hex(_ text: String) -> String {
    hex(Insecure.MD5.hash(data: Data(text.utf8)))
}

// 5. Return the HMAC-SHA256 of the message, with the key made from the bytes
// of `secret`, in hex. (Lesson 159)
func hmacHex(_ message: String, secret: String) -> String {
    let key = SymmetricKey(data: Data(secret.utf8))
    return hex(HMAC<SHA256>.authenticationCode(for: Data(message.utf8), using: key))
}

// 6. Return true if `code` is the right HMAC-SHA256 for the message and key.
// (Lesson 159)
func isAuthentic(_ message: Data, code: Data, key: SymmetricKey) -> Bool {
    HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: key)
}

// 7. Return the key's bytes as Base64 text. (Lesson 160)
func base64(of key: SymmetricKey) -> String {
    key.withUnsafeBytes { Data($0) }.base64EncodedString()
}

// 8. Make a key back from Base64 text, or nil if the text is not Base64.
// (Lesson 160)
func key(fromBase64 text: String) -> SymmetricKey? {
    guard let data = Data(base64Encoded: text) else { return nil }
    return SymmetricKey(data: data)
}

// 9. Encrypt the text with AES-GCM and return the combined box. (Lesson 161)
func aesEncrypt(_ text: String, key: SymmetricKey) throws -> Data {
    try AES.GCM.seal(Data(text.utf8), using: key).combined!
}

// 10. Open a combined AES-GCM box and return the text, or nil if it cannot be
// opened, for example because it was changed. (Lesson 161)
func aesDecrypt(_ combined: Data, key: SymmetricKey) -> String? {
    guard let box = try? AES.GCM.SealedBox(combined: combined),
          let data = try? AES.GCM.open(box, using: key) else { return nil }
    return String(decoding: data, as: UTF8.self)
}

// 11. Encrypt with ChaChaPoly and return the combined box as Base64 text.
// (Lesson 162)
func chachaEncrypt(_ text: String, key: SymmetricKey) throws -> String {
    try ChaChaPoly.seal(Data(text.utf8), using: key).combined.base64EncodedString()
}

// 12. The opposite of 11: return the text, or nil if anything is wrong.
// (Lesson 162)
func chachaDecrypt(_ base64: String, key: SymmetricKey) -> String? {
    guard let data = Data(base64Encoded: base64),
          let box = try? ChaChaPoly.SealedBox(combined: data),
          let plain = try? ChaChaPoly.open(box, using: key) else { return nil }
    return String(decoding: plain, as: UTF8.self)
}

// 13. Sign the text with the private key and return the signature.
// (Lesson 163)
func sign(_ text: String, with key: Curve25519.Signing.PrivateKey) throws -> Data {
    try key.signature(for: Data(text.utf8))
}

// 14. Check a signature, given the public key as raw bytes. Return false if
// the bytes are not a valid key. (Lesson 163)
func verify(_ text: String, signature: Data, publicKeyBytes: Data) -> Bool {
    guard let key = try? Curve25519.Signing.PublicKey(rawRepresentation: publicKeyBytes) else {
        return false
    }
    return key.isValidSignature(signature, for: Data(text.utf8))
}

// 15. Return the hex of the Curve25519 signing public key for a private key
// made of 32 copies of `byte`. (Lesson 163)
func publicKeyHex(repeating byte: UInt8) throws -> String {
    let key = try Curve25519.Signing.PrivateKey(rawRepresentation: Data(repeating: byte, count: 32))
    return hex(key.publicKey.rawRepresentation)
}

// 16. Agree on a key: combine my private key with their public key, then
// derive a 32-byte key with HKDF<SHA256>, an empty salt and `info` as the
// shared info. (Lesson 164)
func agreedKey(mine: Curve25519.KeyAgreement.PrivateKey,
               theirs: Curve25519.KeyAgreement.PublicKey,
               info: String) throws -> SymmetricKey {
    let secret = try mine.sharedSecretFromKeyAgreement(with: theirs)
    return secret.hkdfDerivedSymmetricKey(
        using: SHA256.self, salt: Data(), sharedInfo: Data(info.utf8), outputByteCount: 32)
}

// 17. Return `count` secure random bytes from SecRandomCopyBytes, or nil if
// it fails. (Lesson 165)
func secureBytes(_ count: Int) -> [UInt8]? {
    var bytes = [UInt8](repeating: 0, count: count)
    guard SecRandomCopyBytes(kSecRandomDefault, count, &bytes) == errSecSuccess else { return nil }
    return bytes
}

// 18. Return a random token: `byteCount` random bytes in hex, from
// SystemRandomNumberGenerator. (Lesson 165)
func randomToken(byteCount: Int) -> String {
    var generator = SystemRandomNumberGenerator()
    return hex((0..<byteCount).map { _ in UInt8.random(in: 0...255, using: &generator) })
}

// 19. Derive `length` bytes with HKDF<SHA256> and return them in hex.
// (Lesson 166)
func hkdfHex(secret: Data, salt: Data, info: Data, length: Int) -> String {
    let key = HKDF<SHA256>.deriveKey(
        inputKeyMaterial: SymmetricKey(data: secret), salt: salt, info: info, outputByteCount: length)
    return key.withUnsafeBytes { hex($0) }
}

// 20. Store the secret as a generic password in the Keychain, with service
// "learn-swift-extras.quiz13" and account "quiz", read it back, and return
// what you read (nil if anything failed). Always delete the item before you
// return, even after a failure. (Lesson 167)
func keychainRoundTrip(_ secret: String) -> String? {
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "learn-swift-extras.quiz13",
        kSecAttrAccount as String: "quiz",
    ]
    SecItemDelete(query as CFDictionary) // anything left from an earlier run
    defer { SecItemDelete(query as CFDictionary) }

    var item = query
    item[kSecValueData as String] = Data(secret.utf8)
    guard SecItemAdd(item as CFDictionary, nil) == errSecSuccess else { return nil }

    var search = query
    search[kSecReturnData as String] = true
    var result: CFTypeRef?
    guard SecItemCopyMatching(search as CFDictionary, &result) == errSecSuccess,
          let data = result as? Data else { return nil }
    return String(decoding: data, as: UTF8.self)
}
