// 040: Property wrappers for Codable
//
// A property wrapper is a type marked @propertyWrapper with a `wrappedValue`.
// Writing @Name before a property stores it inside one, while code still
// reads it as a plain value. If the wrapper is Codable, it decides how that
// one property is decoded, with no hand-written init(from:). A default for a
// missing key also needs a small extension, as the container handles keys.
//
// Run: ./run 40

import Foundation

// Accepts 12.5 or "12.5".
@propertyWrapper
struct FlexibleDouble: Codable {
    var wrappedValue: Double

    init(wrappedValue: Double) {
        self.wrappedValue = wrappedValue
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let number = try? container.decode(Double.self) {
            wrappedValue = number
        } else if let number = Double(try container.decode(String.self)) {
            wrappedValue = number
        } else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a number")
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue) // always written as a number
    }
}

// An empty array when the key is missing or null.
@propertyWrapper
struct EmptyIfMissing<Element: Codable>: Codable {
    var wrappedValue: [Element] = []

    init(wrappedValue: [Element]) {
        self.wrappedValue = wrappedValue
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        wrappedValue = container.decodeNil() ? [] : try container.decode([Element].self)
    }

    func encode(to encoder: any Encoder) throws {
        try wrappedValue.encode(to: encoder)
    }
}

// Synthesized decoding calls decode(_:forKey:), which fails on a missing key.
// This overload is picked instead for EmptyIfMissing, and allows it.
extension KeyedDecodingContainer {
    func decode<T>(_ type: EmptyIfMissing<T>.Type, forKey key: Key) throws -> EmptyIfMissing<T> {
        try decodeIfPresent(type, forKey: key) ?? EmptyIfMissing(wrappedValue: [])
    }
}

struct Listing: Codable {
    var title: String
    @FlexibleDouble var price: Double
    @EmptyIfMissing var tags: [String]
}

let decoder = JSONDecoder()
let a = try decoder.decode(Listing.self, from: Data(#"{"title": "Desk", "price": "120.5", "tags": ["wood"]}"#.utf8))
let b = try decoder.decode(Listing.self, from: Data(#"{"title": "Chair", "price": 45}"#.utf8))
print(a.title, a.price, a.tags) // Desk 120.5 ["wood"]
print(b.title, b.price, b.tags) // Chair 45.0 []

// The wrapper is invisible in the JSON.
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
print(String(decoding: try encoder.encode(a), as: UTF8.self)) // {"price":120.5,"tags":["wood"],"title":"Desk"}

// TRY IT: write a wrapper that decodes "yes" and "no" as a Bool.
