// 185: Program: a JSON query tool
//
// Picks values out of JSON with a tiny path language, a little like the jq
// tool. A path is a list of steps: `.name` takes a key, `[2]` an index
// (`[-1]` counts from the end), and `[*]` every element, so
// `.users[*].name` lists every user's name. It reads a file, or uses sample
// data. It uses Codable for untyped JSON (lesson 039), typed throws (learn-
// swift-by-examples, lesson 149) and ArgumentParser.
//
// Run: ./run 185
// Also try: ./run 185 '.users[*].name', ./run 185 '.users[-1]' --compact,
// ./run 185 '.store.tags[1]' --file data.json

import ArgumentParser
import Foundation

// Any JSON value.
enum JSON: Codable, Equatable {
    case null, bool(Bool), number(Double), string(String), array([JSON]), object([String: JSON])

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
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
}

enum Step: Equatable {
    case key(String), index(Int), all
}

enum QueryError: Error, CustomStringConvertible {
    case badPath(String)
    case noKey(String)
    case outOfRange(Int)
    case wrongType(String)

    var description: String {
        switch self {
        case .badPath(let rest): "cannot read the path at \"\(rest)\""
        case .noKey(let key): "no key \"\(key)\""
        case .outOfRange(let index): "index \(index) is out of range"
        case .wrongType(let step): "\(step) needs an object or array here"
        }
    }
}

// ".users[0].name" -> [.key("users"), .index(0), .key("name")]
func parsePath(_ path: String) throws(QueryError) -> [Step] {
    var steps: [Step] = []
    var rest = Substring(path)
    while !rest.isEmpty {
        if let match = rest.prefixMatch(of: /\.([A-Za-z_][A-Za-z0-9_]*)/) {
            steps.append(.key(String(match.1)))
            rest = rest[match.range.upperBound...]
        } else if let match = rest.prefixMatch(of: /\[(-?\d+|\*)\]/) {
            steps.append(match.1 == "*" ? .all : .index(Int(match.1)!))
            rest = rest[match.range.upperBound...]
        } else if rest == "." {
            break // "." alone means the whole document
        } else {
            throw .badPath(String(rest))
        }
    }
    return steps
}

// Applies the steps. After [*], each later step applies to every element,
// so the result is a list of values.
func evaluate(_ steps: [Step], on values: [JSON]) throws(QueryError) -> [JSON] {
    guard let step = steps.first else { return values }
    var next: [JSON] = []
    for value in values {
        switch (step, value) {
        case (.key(let key), .object(let object)):
            guard let found = object[key] else { throw .noKey(key) }
            next.append(found)
        case (.index(let index), .array(let array)):
            let position = index < 0 ? array.count + index : index
            guard array.indices.contains(position) else { throw .outOfRange(index) }
            next.append(array[position])
        case (.all, .array(let array)):
            next.append(contentsOf: array)
        case (.all, .object(let object)):
            next.append(contentsOf: object.keys.sorted().map { object[$0]! })
        default:
            throw .wrongType("\(step)")
        }
    }
    return try evaluate(Array(steps.dropFirst()), on: next)
}

let sampleJSON = """
    {
      "store": { "name": "Corner Books", "open": true, "tags": ["new", "used", "rare"] },
      "users": [
        { "name": "Ada", "age": 36, "languages": ["Swift", "C"] },
        { "name": "Grace", "age": 45, "languages": ["COBOL"] },
        { "name": "Linus", "age": 28, "languages": [] }
      ]
    }
    """

struct JSONQuery: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "jq-lite",
        abstract: "Print the parts of a JSON document that a path selects."
    )

    @Argument(help: "Paths such as .users[0].name or .users[*].age. With none, a few examples run.")
    var paths: [String] = []

    @Option(name: .shortAndLong, help: "The JSON file to read. Without it, sample data is used.")
    var file: String?

    @Flag(help: "Print each result on one line.")
    var compact = false

    mutating func run() throws {
        let data: Data
        if let file {
            guard let contents = FileManager.default.contents(atPath: file) else {
                throw ValidationError("cannot read \(file)")
            }
            data = contents
        } else {
            data = Data(sampleJSON.utf8)
        }
        let document = try JSONDecoder().decode(JSON.self, from: data)

        let encoder = JSONEncoder()
        encoder.outputFormatting = compact ? [.sortedKeys, .withoutEscapingSlashes]
                                           : [.sortedKeys, .prettyPrinted, .withoutEscapingSlashes]

        let queries = paths.isEmpty ? [".store.name", ".users[*].name", ".users[-1]", ".store.tags[5]"] : paths
        var failed = false
        for path in queries {
            if paths.isEmpty { print("$ \(path)") }
            do {
                for value in try evaluate(try parsePath(path), on: [document]) {
                    print(String(decoding: try encoder.encode(value), as: UTF8.self))
                }
            } catch let error as QueryError {
                print("error: \(error)")
                failed = true
            }
        }
        if failed && !paths.isEmpty { throw ExitCode(1) }
    }
}

JSONQuery.main()

// ./run 185 prints:
// $ .store.name
// "Corner Books"
// $ .users[*].name
// "Ada"
// "Grace"
// "Linus"
// $ .users[-1]
// { "age" : 28, "languages" : [ ], "name" : "Linus" }   (over several lines)
// $ .store.tags[5]
// error: index 5 is out of range

// TRY IT: add a step `.length` that gives the number of elements in an array.
