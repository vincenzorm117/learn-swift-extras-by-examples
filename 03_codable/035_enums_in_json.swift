// 035: Enums in JSON
//
// An enum with String raw values is encoded as its raw value, which is what
// most JSON uses for a fixed set of choices. An unknown value fails to decode,
// so if new values may appear later, add a fallback case. Enums with
// associated values get Codable too, as an object keyed by the case name.
//
// Run: ./run 35

import Foundation

enum Status: String, Codable {
    case active, suspended
    case pendingReview = "pending_review"
}

struct Member: Codable {
    var name: String
    var status: Status
}

let decoder = JSONDecoder()
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys

let member = try decoder.decode(Member.self, from: Data(#"{"name": "Ada", "status": "pending_review"}"#.utf8))
print(member.status) // pendingReview
print(String(decoding: try encoder.encode(member), as: UTF8.self)) // {"name":"Ada","status":"pending_review"}

// A value the enum does not know is an error...
let future = #"{"name": "Bo", "status": "on_holiday"}"#
print((try? decoder.decode(Member.self, from: Data(future.utf8))) == nil) // true

// ...unless the enum keeps a case for anything else.
enum Plan: Codable, Equatable {
    case free, pro
    case other(String)

    init(from decoder: any Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        switch text {
        case "free": self = .free
        case "pro": self = .pro
        default: self = .other(text)
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .free: try container.encode("free")
        case .pro: try container.encode("pro")
        case .other(let text): try container.encode(text)
        }
    }
}
for plan in try decoder.decode([Plan].self, from: Data(#"["pro", "team"]"#.utf8)) {
    print(plan) // pro, then other("team")
}

// Associated values: Swift writes the code, keyed by case and label.
enum Shape: Codable {
    case circle(radius: Double)
    case rectangle(width: Double, height: Double)
}
print(String(decoding: try encoder.encode([Shape.circle(radius: 2), .rectangle(width: 3, height: 4)]), as: UTF8.self))
// [{"circle":{"radius":2}},{"rectangle":{"height":4,"width":3}}]

// TRY IT: add a case `banned` to Status with the JSON value "BANNED".
