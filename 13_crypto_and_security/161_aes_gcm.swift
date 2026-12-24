// 161: Encrypting with AES-GCM
//
// AES.GCM encrypts and authenticates at once. seal turns plain data into a
// sealed box: a nonce (a number used once), the ciphertext, and a tag that
// proves nobody changed it. open checks the tag and gives the data back, or
// throws. Never use one nonce twice with the same key; leave it out and seal
// picks a random one. Here it is fixed only so the output can be checked.
//
// Run: ./run 161

import CryptoKit
import Foundation

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

let key = SymmetricKey(data: Data(repeating: 7, count: 32)) // fixed: for checking only
let message = Data("meet at noon".utf8)

let nonce = try AES.GCM.Nonce(data: Data(repeating: 1, count: 12))
let box = try AES.GCM.seal(message, using: key, nonce: nonce)
print(box.ciphertext.hex) // 1b84ecc3b0de982ebfbbb34f, as long as the message
print(box.tag.hex)        // 048852f7b52a5ab4928933d47efbf42d, 16 bytes

// `combined` is nonce + ciphertext + tag in one Data: the thing to store or send.
// combined is nil only with a nonce that is not 12 bytes; seal() uses 12.
let packed = box.combined!
print(packed.count) // 40: 12 + 12 + 16

// The receiver rebuilds the box and opens it with the same key.
let received = try AES.GCM.SealedBox(combined: packed)
let opened = try AES.GCM.open(received, using: key)
print(String(decoding: opened, as: UTF8.self)) // meet at noon

// Change one byte and opening fails: the tag no longer matches.
var tampered = packed
tampered[15] ^= 1
do {
    _ = try AES.GCM.open(try AES.GCM.SealedBox(combined: tampered), using: key)
} catch {
    print("refused:", error) // refused: authenticationFailure
}

// Authenticated data travels in the clear but is covered by the tag: a header
// can be read by anyone but not changed.
let header = Data("to: ada".utf8)
let withHeader = try AES.GCM.seal(message, using: key, authenticating: header)
print((try? AES.GCM.open(withHeader, using: key, authenticating: Data("to: eve".utf8))) == nil) // true
print(withHeader.nonce.withUnsafeBytes { $0.count }) // 12: a random nonce this time

// TRY IT: seal the same message twice without a nonce. Are the two combined
// values equal? Why is that a good thing?
