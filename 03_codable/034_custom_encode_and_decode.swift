// 034: Writing encode and decode yourself
//
// When a value's JSON form is not an object with one key per property, write
// encode(to:) and init(from:) yourself. A single value container holds one
// plain value, such as a string; an unkeyed container holds an array. Both
// directions should agree, so that what you encode decodes again.
//
// Run: ./run 34

import Foundation

// A colour written in JSON as "#ff8000".
struct Color: Codable, Equatable {
    var red, green, blue: UInt8

    init(red: UInt8, green: UInt8, blue: UInt8) {
        (self.red, self.green, self.blue) = (red, green, blue)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        let hex = [red, green, blue].map { byte in
            let digits = String(byte, radix: 16)
            return digits.count == 1 ? "0" + digits : digits
        }.joined()
        try container.encode("#" + hex)
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard text.count == 7, text.first == "#", let value = UInt32(text.dropFirst(), radix: 16) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a colour: \(text)")
        }
        red = UInt8(value >> 16 & 0xFF)
        green = UInt8(value >> 8 & 0xFF)
        blue = UInt8(value & 0xFF)
    }
}

// A point written as a two-number array, [x, y].
struct Point: Codable {
    var x: Double
    var y: Double

    init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(x)
        try container.encode(y)
    }

    init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        x = try container.decode(Double.self)
        y = try container.decode(Double.self)
    }
}

struct Shape: Codable {
    var fill: Color
    var corners: [Point]
}

let shape = Shape(fill: Color(red: 255, green: 128, blue: 0), corners: [Point(x: 0, y: 0), Point(x: 3, y: 4.5)])
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
let data = try encoder.encode(shape)
print(String(decoding: data, as: UTF8.self)) // {"corners":[[0,0],[3,4.5]],"fill":"#ff8000"}

// And back again.
let back = try JSONDecoder().decode(Shape.self, from: data)
print(back.fill == shape.fill, back.corners[1].y) // true 4.5

// Bad input gives the error we threw.
do {
    _ = try JSONDecoder().decode(Color.self, from: Data(#""orange""#.utf8))
} catch DecodingError.dataCorrupted(let context) {
    print(context.debugDescription) // not a colour: orange
}

// TRY IT: also accept the short form "#f80" when decoding a Color.
