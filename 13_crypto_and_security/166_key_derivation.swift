// 166: Deriving keys with HKDF
//
// HKDF stretches one secret into as many keys as you need. Give it the input
// secret, a salt (not secret, but different per use), and an info string that
// names the purpose. Different info gives unrelated keys, so one shared
// secret can make a separate key for each job. HKDF is for secrets that are
// already strong. Passwords are weak and need a slow function such as PBKDF2
// instead, which CryptoKit does not provide.
//
// Run: ./run 166

import CryptoKit
import Foundation

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

func bytes(of key: SymmetricKey) -> String {
    key.withUnsafeBytes { Data($0) }.hex
}

// A readable stand-in so the output repeats. A real master secret is 32
// random bytes, as made in lesson 164, never a phrase.
let master = SymmetricKey(data: Data("stand-in for 32 random bytes....".utf8))
let salt = Data("app salt".utf8)

let encryptionKey = HKDF<SHA256>.deriveKey(
    inputKeyMaterial: master,
    salt: salt,
    info: Data("encryption".utf8),
    outputByteCount: 32
)
let signingKey = HKDF<SHA256>.deriveKey(
    inputKeyMaterial: master,
    salt: salt,
    info: Data("signing".utf8),
    outputByteCount: 32
)

print(bytes(of: encryptionKey))
// 4650d485795edebec516570d869129a0c8243209345b8ec954b6a98058e6581d
print(bytes(of: signingKey))
// 979bc8328ba6040276db5a02bdf0e2c00b838971826bd6e20ad5c2c51c9c084c
print(encryptionKey == signingKey) // false: unrelated keys from one secret

// The same inputs always give the same key, so both sides can derive it.
let again = HKDF<SHA256>.deriveKey(
    inputKeyMaterial: master, salt: salt, info: Data("encryption".utf8), outputByteCount: 32)
print(again == encryptionKey) // true

// Any length you need, here 16 bytes for AES-128.
print(HKDF<SHA256>.deriveKey(inputKeyMaterial: master, outputByteCount: 16).bitCount) // 128

// The two steps can be done apart: extract a fixed-size key from the secret,
// then expand it into keys.
let prk = HKDF<SHA256>.extract(inputKeyMaterial: master, salt: salt)
let expanded = HKDF<SHA256>.expand(pseudoRandomKey: prk, info: Data("encryption".utf8), outputByteCount: 32)
print(expanded == encryptionKey) // true

// TRY IT: derive a key with info "encryption v2". Is it related to the first?
