// 164: Key agreement: a shared secret over an open line
//
// Two people can agree on a secret while others listen. Each makes a key pair
// and sends the other only the public key. Each combines their own private key
// with the other's public key, and both get the same shared secret, which a
// listener cannot work out. The raw secret is then turned into a proper key
// with HKDF (lesson 166) before it is used for encryption.
//
// Run: ./run 164

import CryptoKit
import Foundation

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

// Fixed private keys, so the output can be checked. Real ones are random:
// Curve25519.KeyAgreement.PrivateKey().
let alice = try Curve25519.KeyAgreement.PrivateKey(rawRepresentation: Data(repeating: 1, count: 32))
let bob = try Curve25519.KeyAgreement.PrivateKey(rawRepresentation: Data(repeating: 2, count: 32))

// Only these cross the network.
let alicePublic = alice.publicKey
let bobPublic = bob.publicKey

let aliceSecret = try alice.sharedSecretFromKeyAgreement(with: bobPublic)
let bobSecret = try bob.sharedSecretFromKeyAgreement(with: alicePublic)
print(aliceSecret == bobSecret) // true

// A shared secret does not let you see its bytes directly: the intended use is
// to derive keys from it. Here both sides derive the same 256-bit key.
func deriveKey(_ secret: SharedSecret) -> SymmetricKey {
    secret.hkdfDerivedSymmetricKey(
        using: SHA256.self,
        salt: Data("lesson 164".utf8),
        sharedInfo: Data("chat v1".utf8),
        outputByteCount: 32
    )
}
let aliceKey = deriveKey(aliceSecret)
let bobKey = deriveKey(bobSecret)
print(aliceKey == bobKey) // true
print(aliceKey.withUnsafeBytes { Data($0) }.hex)
// 997ae0e27f2bca2221e3679166925236afce09e425d27805e9f79a45414cbb88

// Alice encrypts with her copy; Bob opens with his.
let box = try ChaChaPoly.seal(Data("hi Bob".utf8), using: aliceKey)
print(String(decoding: try ChaChaPoly.open(box, using: bobKey), as: UTF8.self)) // hi Bob

// Signing keys and agreement keys are different types, even on one curve.
// _ = try alice.sharedSecretFromKeyAgreement(with: Curve25519.Signing.PrivateKey().publicKey) // ERROR: cannot convert value of type 'Curve25519.Signing.PublicKey' to expected argument type 'Curve25519.KeyAgreement.PublicKey'

// TRY IT: add a third person, Carol. Does Alice's secret with Carol match her
// secret with Bob?
