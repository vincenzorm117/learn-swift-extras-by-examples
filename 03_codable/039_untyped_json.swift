// 039: JSON without a fixed type
//
// Sometimes you do not know the JSON's shape in advance, or only need one
// value from deep inside it. JSONSerialization gives plain dictionaries and
// arrays of Any, which must be cast at every step. A small JSON enum is a
// safer choice: it is Codable, Equatable, and can be switched over.
//
// Run: ./run 39

import Foundation

let json = #"{"name": "Ada", "langs": ["Swift", "C"], "meta": {"stars": 42, "verified": true}}"#
let data = Data(json.utf8)

// The old way: Any, and a cast for every step.
let object = try JSONSerialization.jsonObject(with: data) as! [String: Any]
let meta = object["meta"] as! [String: Any]
print(meta["stars"] as! Int) // 42
print((object["langs"] as? [String])?.count ?? 0) // 2

// A JSON enum: one case for each kind of JSON value.
enum JSON: Codable, Equatable {
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([JSON])
    case object([String: JSON])

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        // Try each kind in turn. Bool goes before Double, so true stays true.
        if container.decodeNil() { self = .null }
        else if let value = try? container.decode(Bool.self) { self = .bool(value) }
        else if let value = try? container.decode(Double.self) { self = .number(value) }
        else if let value = try? container.decode(String.self) { self = .string(value) }
        else if let value = try? container.decode([JSON].self) { self = .array(value) }
        else { self = .object(try container.decode([String: JSON].self)) }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null: try container.encodeNil()
        case .bool(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .string(let value): try container.encode(value)
        case .array(let value): try container.encode(value)
        case .object(let value): try container.encode(value)
        }
    }

    // A subscript lets you write value["meta"]. It is like a method, called
    // with square brackets.
    subscript(key: String) -> JSON? {
        if case .object(let fields) = self { fields[key] } else { nil }
    }
}

let value = try JSONDecoder().decode(JSON.self, from: data)
if case .number(let stars)? = value["meta"]?["stars"] {
    print(stars) // 42.0: JSON numbers come back as Double here
}
print(value["meta"]?["verified"] == .bool(true)) // true
print(value["nope"] as Any) // nil

if case .array(let langs)? = value["langs"] {
    print(langs.count) // 2
}

// It encodes back to the same JSON.
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
print(String(decoding: try encoder.encode(value), as: UTF8.self))
// {"langs":["Swift","C"],"meta":{"stars":42,"verified":true},"name":"Ada"}

// TRY IT: add a subscript that takes an Int, for reaching into arrays.
