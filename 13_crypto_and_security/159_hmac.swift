// 159: HMAC: a hash only the key holders can make
//
// Anyone can compute a SHA256 digest, so a digest alone cannot prove who sent
// a message. An HMAC mixes a secret key into the hash. Only someone with the
// key can make the right code for a message, and changing the message without
// the key shows up at once. Webhooks and signed cookies work this way.
//
// Run: ./run 159

import CryptoKit
import Foundation

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

// A fixed key, so the output can be checked. Real keys are random (lesson 160).
let key = SymmetricKey(data: Data("my secret key".utf8))
let message = Data("amount=100&to=ada".utf8)

let code = HMAC<SHA256>.authenticationCode(for: message, using: key)
print(code.hex)
// 22ac717046fd5325bd2b5496b61b87762217f5a595a010b9cb0816aec962c52e

// The receiver, who has the key, checks the code it was sent.
print(HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: key)) // true

// A changed message does not match.
let forged = Data("amount=900&to=eve".utf8)
print(HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: forged, using: key)) // false

// Nor does the right message with the wrong key.
let otherKey = SymmetricKey(data: Data("guess".utf8))
print(HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: otherKey)) // false

// HMAC works with any of the hash functions.
print(HMAC<SHA512>.authenticationCode(for: message, using: key).byteCount) // 64

// Codes arriving as bytes, such as from hex in a header, compare as Data.
let received = Data(code)
print(Data(HMAC<SHA256>.authenticationCode(for: message, using: key)) == received) // true

// TRY IT: compute the same HMAC in a terminal with
// echo -n 'amount=100&to=ada' | openssl dgst -sha256 -hmac 'my secret key'
