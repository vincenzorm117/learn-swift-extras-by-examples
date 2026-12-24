// Worked answers for quiz 3: Codable
//
// There is often more than one good answer. If the checks pass, yours is fine.

// Types used by several challenges. There is nothing to change here.
struct Movie: Codable, Equatable {
    var title: String
    var year: Int
}

struct Meeting: Codable {
    var title: String
    var at: Date
}

// 1. Encode any Encodable value as JSON text with its keys sorted.
// (Lesson 027)
func json<T: Encodable>(_ value: T) -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = .sortedKeys
    return String(decoding: try! encoder.encode(value), as: UTF8.self)
}

// 2. Decode JSON text such as {"a": 1} into a dictionary. Return nil if it
// is not a JSON object of whole numbers. (Lesson 028)
func scores(_ text: String) -> [String: Int]? {
    try? JSONDecoder().decode([String: Int].self, from: Data(text.utf8))
}

// 3. Decode a JSON array of movies. Return an empty array if the JSON cannot
// be decoded. (Lesson 028)
func movies(_ text: String) -> [Movie] {
    (try? JSONDecoder().decode([Movie].self, from: Data(text.utf8))) ?? []
}

// 4. Decode a Track from JSON such as {"track_name": "Intro",
// "duration_ms": 95000}. The name comes from "track_name", and `seconds` is
// "duration_ms" divided by 1000. (Lesson 029)
struct Track: Decodable {
    var name: String
    var seconds: Int

    init(from decoder: any Decoder) throws {
        enum Keys: String, CodingKey {
            case name = "track_name"
            case milliseconds = "duration_ms"
        }
        let container = try decoder.container(keyedBy: Keys.self)
        name = try container.decode(String.self, forKey: .name)
        seconds = try container.decode(Int.self, forKey: .milliseconds) / 1000
    }
}

// 5. Decode any Decodable type from JSON whose keys are in snake_case, such
// as "first_name" for `firstName`. Return nil if it cannot be decoded.
// (Lesson 030)
func decodeSnakeCase<T: Decodable>(_ type: T.Type, from text: String) -> T? {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return try? decoder.decode(type, from: Data(text.utf8))
}

// 6. Encode any Encodable value as JSON with snake_case keys, sorted.
// (Lesson 030)
func snakeCaseJSON<T: Encodable>(_ value: T) -> String {
    let encoder = JSONEncoder()
    encoder.keyEncodingStrategy = .convertToSnakeCase
    encoder.outputFormatting = .sortedKeys
    return String(decoding: try! encoder.encode(value), as: UTF8.self)
}

// 7. Decode a Meeting whose "at" is ISO 8601 text, such as
// "2026-07-14T09:30:00Z". Return nil if it cannot be decoded. (Lesson 031)
func meeting(_ text: String) -> Meeting? {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    return try? decoder.decode(Meeting.self, from: Data(text.utf8))
}

// 8. Encode a Meeting with sorted keys and "at" as whole seconds since 1970.
// (Lesson 031)
func unixJSON(_ meeting: Meeting) -> String {
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .secondsSince1970
    encoder.outputFormatting = .sortedKeys
    return String(decoding: try! encoder.encode(meeting), as: UTF8.self)
}

// 9. Decode Options, using "black" for a missing or null "color" and 10 for
// a missing or null "size". (Lesson 032)
struct Options: Decodable {
    var color: String
    var size: Int

    init(from decoder: any Decoder) throws {
        enum Keys: String, CodingKey { case color, size }
        let container = try decoder.container(keyedBy: Keys.self)
        color = try container.decodeIfPresent(String.self, forKey: .color) ?? "black"
        size = try container.decodeIfPresent(Int.self, forKey: .size) ?? 10
    }
}

// 10. Decode a JSON array of contacts, where "phone" may be missing or null,
// and count the ones that have a phone. Return 0 if the JSON cannot be
// decoded. (Lesson 032)
struct Contact: Codable {
    var name: String
    var phone: String?
}

func countWithPhone(_ text: String) -> Int {
    let contacts = (try? JSONDecoder().decode([Contact].self, from: Data(text.utf8))) ?? []
    return contacts.filter { $0.phone != nil }.count
}

// 11. Decode Weather from JSON shaped like
// {"location": {"city": "Oslo"}, "current": {"temp_c": -3.5}}. (Lesson 033)
struct Weather: Decodable {
    var city: String
    var temperature: Double

    init(from decoder: any Decoder) throws {
        enum Top: String, CodingKey { case location, current }
        enum Location: String, CodingKey { case city }
        enum Current: String, CodingKey { case temperature = "temp_c" }
        let top = try decoder.container(keyedBy: Top.self)
        city = try top.nestedContainer(keyedBy: Location.self, forKey: .location).decode(String.self, forKey: .city)
        temperature = try top.nestedContainer(keyedBy: Current.self, forKey: .current).decode(Double.self, forKey: .temperature)
    }
}

// 12. Encode and decode a Pair as a two-number JSON array, [a, b].
// (Lesson 034)
struct Pair: Codable, Equatable {
    var a: Int
    var b: Int

    init(a: Int, b: Int) { (self.a, self.b) = (a, b) }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.unkeyedContainer()
        try container.encode(a)
        try container.encode(b)
    }

    init(from decoder: any Decoder) throws {
        var container = try decoder.unkeyedContainer()
        a = try container.decode(Int.self)
        b = try container.decode(Int.self)
    }
}

// 13. Encode and decode a Temperature as text such as "21.5C". Decoding
// throws an error if the text does not end in "C" or the rest is not a
// number. (Lesson 034)
struct Temperature: Codable, Equatable {
    var celsius: Double

    init(celsius: Double) { self.celsius = celsius }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode("\(celsius)C")
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        guard text.hasSuffix("C"), let value = Double(text.dropLast()) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "not a temperature: \(text)")
        }
        celsius = value
    }
}

// 14. Decode a JSON array of priority names, keeping only the ones Priority
// knows, in order. Return an empty array if it is not an array of strings.
// (Lesson 035)
enum Priority: String, Codable {
    case low, normal, high
}

func knownPriorities(_ text: String) -> [Priority] {
    let names = (try? JSONDecoder().decode([String].self, from: Data(text.utf8))) ?? []
    return names.compactMap { Priority(rawValue: $0) }
}

// 15. Encode and decode a Size: "small" and "large" are text, and a custom
// size is a plain number. (Lesson 035)
enum Size: Codable, Equatable {
    case small, large
    case custom(Int)

    init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let number = try? container.decode(Int.self) {
            self = .custom(number)
            return
        }
        let text = try container.decode(String.self)
        switch text {
        case "small": self = .small
        case "large": self = .large
        default: throw DecodingError.dataCorruptedError(in: container, debugDescription: "unknown size \(text)")
        }
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .small: try container.encode("small")
        case .large: try container.encode("large")
        case .custom(let number): try container.encode(number)
        }
    }
}

// 16. Decode a Payment from {"method": "card", "last4": "4242"} or
// {"method": "cash"}. Any other method throws an error. (Lesson 036)
enum Payment: Decodable, Equatable {
    case card(last4: String)
    case cash

    init(from decoder: any Decoder) throws {
        enum Keys: String, CodingKey { case method, last4 }
        let container = try decoder.container(keyedBy: Keys.self)
        switch try container.decode(String.self, forKey: .method) {
        case "card": self = .card(last4: try container.decode(String.self, forKey: .last4))
        case "cash": self = .cash
        default: throw DecodingError.dataCorruptedError(forKey: .method, in: container, debugDescription: "unknown method")
        }
    }
}

// 17. Try to decode a Movie, and describe the result: "ok", "missing KEY",
// "wrong type for KEY" or "not JSON". (Lesson 037)
func diagnose(_ text: String) -> String {
    do {
        _ = try JSONDecoder().decode(Movie.self, from: Data(text.utf8))
        return "ok"
    } catch DecodingError.keyNotFound(let key, _) {
        return "missing \(key.stringValue)"
    } catch DecodingError.typeMismatch(_, let context) {
        return "wrong type for \(context.codingPath.last?.stringValue ?? "?")"
    } catch {
        return "not JSON"
    }
}

// 18. Try to decode an array of movies. If it fails, return the coding path
// of the problem, joined with ".", such as "Index 1.year". Return "" if it
// decodes. (Lesson 037)
func problemPath(_ text: String) -> String {
    do {
        _ = try JSONDecoder().decode([Movie].self, from: Data(text.utf8))
        return ""
    } catch let error as DecodingError {
        switch error {
        case .keyNotFound(let key, let context):
            return (context.codingPath + [key]).map(\.stringValue).joined(separator: ".")
        case .typeMismatch(_, let context), .valueNotFound(_, let context), .dataCorrupted(let context):
            return context.codingPath.map(\.stringValue).joined(separator: ".")
        @unknown default:
            return "?"
        }
    } catch {
        return "?"
    }
}

// 19. Encode the movie as an XML property list, as text. (Lesson 038)
func plistXML(_ movie: Movie) -> String {
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .xml
    return String(decoding: try! encoder.encode(movie), as: UTF8.self)
}

// 20. Encode the movie as a binary property list and decode it again.
// (Lesson 038)
func plistRoundTrip(_ movie: Movie) -> Movie? {
    let encoder = PropertyListEncoder()
    encoder.outputFormat = .binary
    guard let data = try? encoder.encode(movie) else { return nil }
    return try? PropertyListDecoder().decode(Movie.self, from: data)
}

// 21. Return the keys of a JSON object, sorted, using JSONSerialization.
// Return an empty array if the text is not a JSON object. (Lesson 039)
func topLevelKeys(_ text: String) -> [String] {
    let object = try? JSONSerialization.jsonObject(with: Data(text.utf8))
    return (object as? [String: Any])?.keys.sorted() ?? []
}

// 22. Follow the keys through nested JSON objects and return the whole
// number found there, or nil if any step is missing or it is not a whole
// number. Use JSONSerialization. (Lesson 039)
func number(at path: [String], in text: String) -> Int? {
    guard var current = try? JSONSerialization.jsonObject(with: Data(text.utf8)) else { return nil }
    for key in path {
        guard let object = current as? [String: Any], let next = object[key] else { return nil }
        current = next
    }
    return current as? Int
}

// 23. Finish the Trimmed property wrapper: it decodes a string with the
// spaces and newlines at both ends removed, and encodes it as plain text.
// (Lesson 040)
@propertyWrapper
struct Trimmed: Codable {
    var wrappedValue: String

    init(wrappedValue: String) { self.wrappedValue = wrappedValue }

    init(from decoder: any Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        wrappedValue = text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(wrappedValue)
    }
}

struct Signup: Codable {
    @Trimmed var email: String
}
