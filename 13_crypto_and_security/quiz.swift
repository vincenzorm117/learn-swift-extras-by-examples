// Quiz 13: Crypto and security (lessons 158-167)
//
// Replace each todo() with your own code, then run: ./quiz 13
// Check just one challenge, such as number 3: ./quiz 13 3
// Worked answers: quiz_answers.swift, next to this file

import QuizSupport // todo(), check() and expect()
import CryptoKit
import Foundation
import Security

// 1. Turn bytes into lower-case hex, two digits a byte. (Lesson 158)
func hex(_ bytes: some Sequence<UInt8>) -> String {
    todo()
}

// 2. Return the SHA256 digest of the text's UTF-8 bytes, in hex. (Lesson 158)
func sha256Hex(_ text: String) -> String {
    todo()
}

// 3. Return the SHA256 digest, in hex, of all the parts joined together, but
// feed them to a hasher one at a time instead of joining them. (Lesson 158)
func sha256Hex(parts: [String]) -> String {
    todo()
}

// 4. Return the MD5 digest of the text in hex. (MD5 is broken; it is still
// used as a checksum.) (Lesson 158)
func md5Hex(_ text: String) -> String {
    todo()
}

// 5. Return the HMAC-SHA256 of the message, with the key made from the bytes
// of `secret`, in hex. (Lesson 159)
func hmacHex(_ message: String, secret: String) -> String {
    todo()
}

// 6. Return true if `code` is the right HMAC-SHA256 for the message and key.
// (Lesson 159)
func isAuthentic(_ message: Data, code: Data, key: SymmetricKey) -> Bool {
    todo()
}

// 7. Return the key's bytes as Base64 text. (Lesson 160)
func base64(of key: SymmetricKey) -> String {
    todo()
}

// 8. Make a key back from Base64 text, or nil if the text is not Base64.
// (Lesson 160)
func key(fromBase64 text: String) -> SymmetricKey? {
    todo()
}

// 9. Encrypt the text with AES-GCM and return the combined box. (Lesson 161)
func aesEncrypt(_ text: String, key: SymmetricKey) throws -> Data {
    todo()
}

// 10. Open a combined AES-GCM box and return the text, or nil if it cannot be
// opened, for example because it was changed. (Lesson 161)
func aesDecrypt(_ combined: Data, key: SymmetricKey) -> String? {
    todo()
}

// 11. Encrypt with ChaChaPoly and return the combined box as Base64 text.
// (Lesson 162)
func chachaEncrypt(_ text: String, key: SymmetricKey) throws -> String {
    todo()
}

// 12. The opposite of 11: return the text, or nil if anything is wrong.
// (Lesson 162)
func chachaDecrypt(_ base64: String, key: SymmetricKey) -> String? {
    todo()
}

// 13. Sign the text with the private key and return the signature.
// (Lesson 163)
func sign(_ text: String, with key: Curve25519.Signing.PrivateKey) throws -> Data {
    todo()
}

// 14. Check a signature, given the public key as raw bytes. Return false if
// the bytes are not a valid key. (Lesson 163)
func verify(_ text: String, signature: Data, publicKeyBytes: Data) -> Bool {
    todo()
}

// 15. Return the hex of the Curve25519 signing public key for a private key
// made of 32 copies of `byte`. (Lesson 163)
func publicKeyHex(repeating byte: UInt8) throws -> String {
    todo()
}

// 16. Agree on a key: combine my private key with their public key, then
// derive a 32-byte key with HKDF<SHA256>, an empty salt and `info` as the
// shared info. (Lesson 164)
func agreedKey(mine: Curve25519.KeyAgreement.PrivateKey,
               theirs: Curve25519.KeyAgreement.PublicKey,
               info: String) throws -> SymmetricKey {
    todo()
}

// 17. Return `count` secure random bytes from SecRandomCopyBytes, or nil if
// it fails. (Lesson 165)
func secureBytes(_ count: Int) -> [UInt8]? {
    todo()
}

// 18. Return a random token: `byteCount` random bytes in hex, from
// SystemRandomNumberGenerator. (Lesson 165)
func randomToken(byteCount: Int) -> String {
    todo()
}

// 19. Derive `length` bytes with HKDF<SHA256> and return them in hex.
// (Lesson 166)
func hkdfHex(secret: Data, salt: Data, info: Data, length: Int) -> String {
    todo()
}

// 20. Store the secret as a generic password in the Keychain, with service
// "learn-swift-extras.quiz13" and account "quiz", read it back, and return
// what you read (nil if anything failed). Always delete the item before you
// return, even after a failure. (Lesson 167)
func keychainRoundTrip(_ secret: String) -> String? {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "hex") {
    expect(hex([0, 15, 16, 255]), "000f10ff")
    expect(hex([UInt8]()), "")
}

check(2, "sha256Hex") {
    expect(sha256Hex("abc"), "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
}

check(3, "sha256Hex(parts:)") {
    expect(sha256Hex(parts: ["a", "b", "c"]), sha256Hex("abc"))
    expect(sha256Hex(parts: []), "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855")
}

check(4, "md5Hex") {
    expect(md5Hex("abc"), "900150983cd24fb0d6963f7d28e17f72")
}

check(5, "hmacHex") {
    expect(hmacHex("The quick brown fox jumps over the lazy dog", secret: "key"),
           "f7bc83f430538424b13298e6aa6fb143ef4d59a14946175997479dbc2d1a3cd8")
}

check(6, "isAuthentic") {
    let message = Data("pay 10".utf8)
    let code = Data(HMAC<SHA256>.authenticationCode(for: message, using: testKey()))
    expect(isAuthentic(message, code: code, key: testKey()), true)
    expect(isAuthentic(Data("pay 99".utf8), code: code, key: testKey()), false)
    expect(isAuthentic(message, code: code, key: SymmetricKey(size: .bits256)), false)
}

check(7, "base64(of:)") {
    expect(base64(of: SymmetricKey(data: Data([1, 2, 3]))), "AQID")
}

check(8, "key(fromBase64:)") {
    let original = SymmetricKey(size: .bits256)
    expect(key(fromBase64: base64(of: original)) == original, true)
    expect(key(fromBase64: "not base64!") == nil, true)
}

check(9, "aesEncrypt") {
    let box = (try? aesEncrypt("hello", key: testKey())) ?? Data()
    expect(box.count, 12 + 5 + 16)
    let opened = try? AES.GCM.open(AES.GCM.SealedBox(combined: box), using: testKey())
    expect(opened, Data("hello".utf8))
}

check(10, "aesDecrypt") {
    let box = try! AES.GCM.seal(Data("secret".utf8), using: testKey()).combined!
    expect(aesDecrypt(box, key: testKey()), "secret")
    var changed = box
    changed[changed.count - 1] ^= 1
    expect(aesDecrypt(changed, key: testKey()), nil)
    expect(aesDecrypt(box, key: SymmetricKey(size: .bits256)), nil)
    expect(aesDecrypt(Data([1, 2, 3]), key: testKey()), nil)
}

check(11, "chachaEncrypt") {
    let text = (try? chachaEncrypt("hi", key: testKey())) ?? ""
    let data = Data(base64Encoded: text) ?? Data()
    expect(data.count, 12 + 2 + 16)
    let opened = try? ChaChaPoly.open(ChaChaPoly.SealedBox(combined: data), using: testKey())
    expect(opened, Data("hi".utf8))
}

check(12, "chachaDecrypt") {
    let text = try! ChaChaPoly.seal(Data("round trip".utf8), using: testKey()).combined.base64EncodedString()
    expect(chachaDecrypt(text, key: testKey()), "round trip")
    expect(chachaDecrypt("%%%", key: testKey()), nil)
    expect(chachaDecrypt(text, key: SymmetricKey(size: .bits256)), nil)
}

check(13, "sign") {
    let key = Curve25519.Signing.PrivateKey()
    let signature = (try? sign("ship it", with: key)) ?? Data()
    expect(key.publicKey.isValidSignature(signature, for: Data("ship it".utf8)), true)
}

check(14, "verify") {
    let key = Curve25519.Signing.PrivateKey()
    let signature = try! key.signature(for: Data("ship it".utf8))
    let publicBytes = key.publicKey.rawRepresentation
    expect(verify("ship it", signature: signature, publicKeyBytes: publicBytes), true)
    expect(verify("ship it now", signature: signature, publicKeyBytes: publicBytes), false)
    expect(verify("ship it", signature: signature, publicKeyBytes: Data([1, 2])), false)
}

check(15, "publicKeyHex") {
    expect(try? publicKeyHex(repeating: 1), "8a88e3dd7409f195fd52db2d3cba5d72ca6709bf1d94121bf3748801b40f6f5c")
}

check(16, "agreedKey") {
    let alice = Curve25519.KeyAgreement.PrivateKey()
    let bob = Curve25519.KeyAgreement.PrivateKey()
    let a = try? agreedKey(mine: alice, theirs: bob.publicKey, info: "quiz")
    let b = try? agreedKey(mine: bob, theirs: alice.publicKey, info: "quiz")
    let other = try? agreedKey(mine: bob, theirs: alice.publicKey, info: "other")
    expect(a != nil && a == b, "both sides should get the same key")
    expect(a != other, "different info should give a different key")
    expect(a?.bitCount, 256)
}

check(17, "secureBytes") {
    let first = secureBytes(32)
    expect(first?.count, 32)
    expect(first != secureBytes(32), "two calls should differ")
}

check(18, "randomToken") {
    let token = randomToken(byteCount: 16)
    expect(token.count, 32)
    expect(token.allSatisfy { $0.isHexDigit && !$0.isUppercase }, "lower-case hex only")
    expect(token != randomToken(byteCount: 16), "two tokens should differ")
}

check(19, "hkdfHex") {
    // Test case 1 from RFC 5869, the standard that defines HKDF.
    let secret = Data(repeating: 0x0b, count: 22)
    let salt = Data((0x00...0x0c).map { UInt8($0) })
    let info = Data((0xf0...0xf9).map { UInt8($0) })
    expect(hkdfHex(secret: secret, salt: salt, info: info, length: 42),
           "3cb25f25faacd57a90434f64d0362f2a2d2d0a90cf1a5a4c5db02d56ecc4c5bf34007208d5b887185865")
}

check(20, "keychainRoundTrip") {
    expect(keychainRoundTrip("quiz secret"), "quiz secret")
    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "learn-swift-extras.quiz13",
    ]
    expect(SecItemCopyMatching(query as CFDictionary, nil), errSecItemNotFound)
}

// A fixed key that several checks share.
func testKey() -> SymmetricKey {
    SymmetricKey(data: Data(repeating: 9, count: 32))
}

finish()
