// 160: Symmetric keys
//
// A symmetric key is a secret shared by both sides: the same key locks and
// unlocks. SymmetricKey holds one. Make a new one with SymmetricKey(size:),
// which uses the system's secure random source. To store or send a key, take
// its bytes out with withUnsafeBytes, and make a key from bytes with
// SymmetricKey(data:). Treat those bytes like a password.
//
// Run: ./run 160

import CryptoKit
import Foundation

let key = SymmetricKey(size: .bits256)
print(key.bitCount) // 256

// Every new key is different (it is random).
print(key == SymmetricKey(size: .bits256)) // false

// Getting the bytes out. The closure sees the key's memory directly; copy what
// you need into a Data before it returns.
let bytes = key.withUnsafeBytes { Data($0) }
print(bytes.count) // 32

// Store the bytes, for example as Base64 text...
let saved = bytes.base64EncodedString()
print(saved.count) // 44: such as "q3BvE1...=" (different every run)

// ...and make the same key again later.
let restored = SymmetricKey(data: Data(base64Encoded: saved)!)
print(restored == key) // true: keys compare by their bytes

// Other sizes. AES uses 128, 192 or 256 bits; ChaChaPoly needs 256.
print(SymmetricKey(size: .bits128).bitCount) // 128

// A key is not text; build it from bytes on purpose.
// let bad = SymmetricKey(data: "hunter2") // ERROR: initializer 'init(data:)' requires that 'String' conform to 'ContiguousBytes'

// A password is not a good key: it is short and guessable. Lesson 166 turns
// other secrets into keys.

// TRY IT: make a 256-bit key and print its bytes in hex. Run it twice.
