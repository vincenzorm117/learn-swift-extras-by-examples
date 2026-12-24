// 027: Encoding JSON
//
// A type that conforms to Codable can be turned into JSON and back. If every
// stored property is itself Codable (strings, numbers, arrays, other Codable
// types), Swift writes the code for you. JSONEncoder does the encoding and
// gives back Data, the bytes of the JSON text.
//
// Run: ./run 27

import Foundation

struct Address: Codable {
    var city: String
    var postcode: String
}

struct User: Codable {
    var name: String
    var age: Int
    var tags: [String]
    var address: Address
}

let user = User(name: "Ada", age: 36, tags: ["admin", "maths"], address: Address(city: "London", postcode: "W1"))

let encoder = JSONEncoder()
let data = try encoder.encode(user)
print(String(decoding: data, as: UTF8.self))
// {"name":"Ada","age":36,"tags":["admin","maths"],"address":{"city":"London","postcode":"W1"}}
// (the order of the keys is not guaranteed)

// Easier to read, with keys in a fixed order.
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
print(String(decoding: try encoder.encode(user.address), as: UTF8.self))
// {
//   "city" : "London",
//   "postcode" : "W1"
// }

// Arrays and dictionaries of Codable values are Codable too.
encoder.outputFormatting = [.sortedKeys]
print(String(decoding: try encoder.encode(["b": 2, "a": 1]), as: UTF8.self)) // {"a":1,"b":2}
print(String(decoding: try encoder.encode([1.5, 2]), as: UTF8.self)) // [1.5,2]

// Slashes are escaped unless you ask otherwise.
print(String(decoding: try encoder.encode(["path": "a/b"]), as: UTF8.self)) // {"path":"a\/b"}
encoder.outputFormatting.insert(.withoutEscapingSlashes)
print(String(decoding: try encoder.encode(["path": "a/b"]), as: UTF8.self)) // {"path":"a/b"}

// Every stored property must be Codable for Swift to write the code.
struct Window: Encodable {
    var title: String
    // var owner: NSObject // ERROR: type 'Window' does not conform to protocol 'Encodable'
}

// TRY IT: add an optional `email: String?` to User, leave it nil, and see
// what the JSON looks like.
