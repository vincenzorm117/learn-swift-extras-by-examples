// 009: Data and bytes
//
// Data is a buffer of raw bytes: the contents of a file, a network reply, an
// encoded image. It is a collection of UInt8, so the usual collection tools
// work on it. Text becomes bytes through an encoding, almost always UTF-8.
//
// Run: ./run 9

import Foundation

var data = Data("héllo".utf8)
print(data.count) // 6: "é" takes two bytes in UTF-8
print(Array(data)) // [104, 195, 169, 108, 108, 111]
print(data.first!) // 104, the byte for "h"

data.append(contentsOf: [33, 10]) // "!" and a newline
print(data) // 8 bytes

// Back to text. String(decoding:as:) always succeeds, replacing broken
// bytes; String(data:encoding:) returns nil instead.
print(String(decoding: data, as: UTF8.self), terminator: "") // héllo!
let broken = Data([0x68, 0xFF, 0x69])
print(String(decoding: broken, as: UTF8.self)) // h\u{FFFD}i, shown as h�i
print(String(data: broken, encoding: .utf8) as Any) // nil

// Data from raw byte values, and from an integer.
let bytes = Data([0xCA, 0xFE])
print(bytes.map { $0 }) // [202, 254]
let number: UInt32 = 1
let littleEndian = withUnsafeBytes(of: number.littleEndian) { Data($0) }
print(Array(littleEndian)) // [1, 0, 0, 0]

// A slice of Data keeps the indices of the original, so it may not start at 0.
let tail = data.dropFirst(2)
print(tail.startIndex) // 2
// print(tail[0]) // would crash: index 0 is not in the slice
print(Data(tail)[0]) // 169: copying into a new Data starts again at 0

// TRY IT: count how many bytes in Data("naïve café".utf8) are above 127.
