// 163: Signatures: Curve25519 and P256
//
// A signature uses a pair of keys. The private key signs and stays secret; the
// public key checks signatures and can be given to anyone. So a public key can
// prove a message came from the one holder of the private key, which an HMAC
// (lesson 159) cannot do. CryptoKit offers Curve25519 (Ed25519) and the NIST
// curves P256, P384 and P521. Each signature is different, even for the same
// message, so those lines print true or false rather than bytes.
//
// Run: ./run 163

import CryptoKit
import Foundation

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

let message = Data("release 2.0 is ready".utf8)

// A new private key is random. Its public key comes from it.
let privateKey = Curve25519.Signing.PrivateKey()
let publicKey = privateKey.publicKey

let signature = try privateKey.signature(for: message)
print(signature.count) // 64

print(publicKey.isValidSignature(signature, for: message)) // true
print(publicKey.isValidSignature(signature, for: Data("release 2.1".utf8))) // false

// Another key pair cannot vouch for this signature.
let stranger = Curve25519.Signing.PrivateKey().publicKey
print(stranger.isValidSignature(signature, for: message)) // false

// Keys travel as raw bytes. A private key made from fixed bytes always has
// the same public key, so this line is the same every run.
let fixed = try Curve25519.Signing.PrivateKey(rawRepresentation: Data(repeating: 1, count: 32))
print(fixed.publicKey.rawRepresentation.hex)
// 8a88e3dd7409f195fd52db2d3cba5d72ca6709bf1d94121bf3748801b40f6f5c

// Someone who has only the public key's bytes can still check.
let shared = try Curve25519.Signing.PublicKey(rawRepresentation: publicKey.rawRepresentation)
print(shared.isValidSignature(signature, for: message)) // true

// P256 works the same way; its signatures have a type of their own, with DER
// bytes for other systems.
let p256Key = P256.Signing.PrivateKey()
let p256Signature = try p256Key.signature(for: message)
print(p256Key.publicKey.isValidSignature(p256Signature, for: message)) // true
print(p256Signature.rawRepresentation.count) // 64
print(p256Key.publicKey.pemRepresentation.hasPrefix("-----BEGIN PUBLIC KEY-----")) // true

// A P256 key cannot check a Curve25519 signature, and the types say so.
// _ = p256Key.publicKey.isValidSignature(signature, for: message) // ERROR: cannot convert value of type 'Data' to expected argument type 'P256.Signing.ECDSASignature'

// TRY IT: sign the contents of a file, then change one byte of the file and
// check the signature again.
