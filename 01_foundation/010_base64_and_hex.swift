// 010: Base64 and hex
//
// Raw bytes cannot go straight into JSON, a URL or a terminal. Base64 turns
// any bytes into plain letters, digits, "+" and "/", at a cost of a third more
// space. Hex uses two digits per byte: longer, but easy to read, which is why
// hashes are shown that way.
//
// Run: ./run 10

import Foundation

let data = Data("Swift!".utf8)

let encoded = data.base64EncodedString()
print(encoded) // U3dpZnQh

// Decoding returns nil for text that is not valid base64.
let decoded = Data(base64Encoded: encoded)!
print(String(decoding: decoded, as: UTF8.self)) // Swift!
print(Data(base64Encoded: "@@@") as Any) // nil

// Lengths that are not a multiple of 3 are padded with "=".
print(Data("Hi".utf8).base64EncodedString()) // SGk=

// Hex: each byte becomes two digits, with a leading zero when needed.
func hex(_ data: Data) -> String {
    data.map { byte in
        let digits = String(byte, radix: 16)
        return digits.count == 1 ? "0" + digits : digits
    }.joined()
}
print(hex(Data([0, 10, 255]))) // 000aff
print(hex(data)) // 537769667421

// And back again, two characters at a time.
func bytes(fromHex text: String) -> Data? {
    guard text.count % 2 == 0 else { return nil }
    var result = Data()
    var index = text.startIndex
    while index < text.endIndex {
        let next = text.index(index, offsetBy: 2)
        guard let byte = UInt8(text[index..<next], radix: 16) else { return nil }
        result.append(byte)
        index = next
    }
    return result
}
print(String(decoding: bytes(fromHex: "537769667421")!, as: UTF8.self)) // Swift!
print(bytes(fromHex: "zz") as Any) // nil

// TRY IT: base64-encode your name, then decode it again.
