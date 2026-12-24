// 158: Hashing: SHA256 and friends
//
// A cryptographic hash turns any amount of data into a short, fixed-size
// digest. The same input always gives the same digest, and it is not practical
// to find another input with the same one, so a digest can stand for the data:
// to check a download, or to spot a change. CryptoKit has the SHA-2 family,
// SHA-3, and, under `Insecure`, the old MD5 and SHA-1, which are broken.
//
// Run: ./run 158

import CryptoKit
import Foundation

// Digests are sequences of bytes. Show them as hex, two digits a byte.
extension Sequence where Element == UInt8 {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}

let data = Data("hello".utf8)

print(SHA256.hash(data: data).hex)
// 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824
print(SHA384.hash(data: data).hex.prefix(32), "...") // 59e1748777448c69de6b800d7a33bbfb ...
print(SHA512.hash(data: data).hex.prefix(32), "...") // 9b71d224bd62f3785d96d46ad3ea3d73 ...
print(SHA3_256.hash(data: data).hex)
// 3338be694f50c5f338814986cdf0686453a888b84f424d792af4b9202398f392
print(Insecure.MD5.hash(data: data).hex) // 5d41402abc4b2a76b9719d911017c592

// A tiny change to the input gives a completely different digest.
print(SHA256.hash(data: Data("hellp".utf8)).hex.prefix(16)) // fdd7585e08c4e2af

// The sizes are fixed, whatever the input.
print(SHA256.byteCount, SHA512.byteCount) // 32 64

// For data that arrives in parts, feed a hasher bit by bit.
var hasher = SHA256()
hasher.update(data: Data("hel".utf8))
hasher.update(data: Data("lo".utf8))
print(hasher.finalize().hex == SHA256.hash(data: data).hex) // true

// Digests compare with ==, in a way that takes the same time whether they
// match or not, so timing gives nothing away.
print(SHA256.hash(data: data) == SHA256.hash(data: Data("hello".utf8))) // true

// Digests of different algorithms are different types. (The message is
// roundabout: the only == that could fit compares a digest with raw bytes.)
// print(SHA256.hash(data: data) == SHA512.hash(data: data)) // ERROR: operator function '==' requires that 'SHA512.Digest' (aka 'SHA512Digest') conform to 'DataProtocol'

// TRY IT: hash the contents of a file you write to the temporary folder, and
// compare with `shasum -a 256` in a terminal.
