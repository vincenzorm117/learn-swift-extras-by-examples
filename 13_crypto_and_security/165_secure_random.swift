// 165: Secure random numbers
//
// Keys, nonces and tokens need randomness an attacker cannot predict.
// SystemRandomNumberGenerator, which `Int.random(in:)` uses by default, takes
// it from the operating system and is safe for this. SecRandomCopyBytes, from
// the Security framework, fills a buffer of bytes the same way. A seeded
// generator (lesson 144) is the opposite: good for tests, useless for secrets.
// Everything here is random, so each run prints something different.
//
// Run: ./run 165

import Foundation
import Security

extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

// The default generator for random(in:) is already the secure one.
print(Int.random(in: 1...6)) // a dice roll, such as 4

// Naming it shows what is going on, and works with any random(in:using:).
var generator = SystemRandomNumberGenerator()
print(UInt64.random(in: 0...UInt64.max, using: &generator)) // a large random number

// 16 random bytes for a token.
let token = (0..<16).map { _ in UInt8.random(in: 0...255, using: &generator) }
print(token.hex) // 32 hex digits, such as 9f3c...

// SecRandomCopyBytes fills memory you give it, and returns a status code.
var bytes = [UInt8](repeating: 0, count: 16)
let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
print(status == errSecSuccess) // true
print(bytes.hex) // 32 more hex digits

// A URL-safe token: random bytes as Base64, with the two awkward characters
// swapped and the padding dropped.
let urlToken = Data(bytes).base64EncodedString()
    .replacingOccurrences(of: "+", with: "-")
    .replacingOccurrences(of: "/", with: "_")
    .replacingOccurrences(of: "=", with: "")
print(urlToken.count) // 22

// A random element from a collection uses the same generator.
print(["red", "green", "blue"].randomElement()!) // one of the three

// TRY IT: write a function that makes a random 8-digit PIN as a String, with
// leading zeros kept.
