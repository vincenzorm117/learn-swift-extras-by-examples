// 162: ChaChaPoly: the other cipher
//
// ChaChaPoly (ChaCha20-Poly1305) does the same job as AES-GCM with the same
// shape of API: seal, a sealed box, open. It is fast in software, so it is the
// usual choice on chips without AES instructions, and TLS offers both. It
// takes a 256-bit key and a 12-byte nonce.
//
// Run: ./run 162

import CryptoKit
import Foundation

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

let key = SymmetricKey(data: Data(repeating: 7, count: 32))
let message = Data("meet at noon".utf8)

// A fixed nonce only so the output can be checked; normally leave it out.
let nonce = try ChaChaPoly.Nonce(data: Data(repeating: 1, count: 12))
let box = try ChaChaPoly.seal(message, using: key, nonce: nonce)
print(box.ciphertext.hex) // 112fe463b08455ed4de6d383
print(box.tag.hex)        // 82ef75a3812fdb92e5d09b617c1c9c8f

// combined is never nil here: ChaChaPoly nonces always have the same size.
let packed = box.combined
print(packed.count) // 40

let opened = try ChaChaPoly.open(ChaChaPoly.SealedBox(combined: packed), using: key)
print(String(decoding: opened, as: UTF8.self)) // meet at noon

// The two ciphers do not mix: a ChaChaPoly box is not an AES one.
// _ = try AES.GCM.open(box, using: key) // ERROR: cannot convert value of type 'ChaChaPoly.SealedBox' to expected argument type 'AES.GCM.SealedBox'

// A key of the wrong size fails when you seal, not when you make it.
do {
    _ = try ChaChaPoly.seal(message, using: SymmetricKey(size: .bits128))
} catch {
    print("refused:", error) // refused: incorrectKeySize
}

// TRY IT: write a function `encrypt(_ text: String, key:) -> String` that
// returns the combined box in Base64, and its opposite `decrypt`.
