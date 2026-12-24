// Quiz 3: Codable (lessons 027-040)
//
// Replace each todo() with your own code, then run: ./quiz 3
// Check just one challenge, such as number 3: ./quiz 3 3
// Worked answers: quiz_answers.swift, next to this file
//
// Some challenges are types: finish the methods marked todo(). The types used
// by several challenges are declared first.

import Foundation
import QuizSupport // todo(), check() and expect()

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
    todo()
}

// 2. Decode JSON text such as {"a": 1} into a dictionary. Return nil if it
// is not a JSON object of whole numbers. (Lesson 028)
func scores(_ text: String) -> [String: Int]? {
    todo()
}

// 3. Decode a JSON array of movies. Return an empty array if the JSON cannot
// be decoded. (Lesson 028)
func movies(_ text: String) -> [Movie] {
    todo()
}

// 4. Decode a Track from JSON such as {"track_name": "Intro",
// "duration_ms": 95000}. The name comes from "track_name", and `seconds` is
// "duration_ms" divided by 1000. (Lesson 029)
struct Track: Decodable {
    var name: String
    var seconds: Int

    init(from decoder: any Decoder) throws {
        todo()
    }
}

// 5. Decode any Decodable type from JSON whose keys are in snake_case, such
// as "first_name" for `firstName`. Return nil if it cannot be decoded.
// (Lesson 030)
func decodeSnakeCase<T: Decodable>(_ type: T.Type, from text: String) -> T? {
    todo()
}

// 6. Encode any Encodable value as JSON with snake_case keys, sorted.
// (Lesson 030)
func snakeCaseJSON<T: Encodable>(_ value: T) -> String {
    todo()
}

// 7. Decode a Meeting whose "at" is ISO 8601 text, such as
// "2026-07-14T09:30:00Z". Return nil if it cannot be decoded. (Lesson 031)
func meeting(_ text: String) -> Meeting? {
    todo()
}

// 8. Encode a Meeting with sorted keys and "at" as whole seconds since 1970.
// (Lesson 031)
func unixJSON(_ meeting: Meeting) -> String {
    todo()
}

// 9. Decode Options, using "black" for a missing or null "color" and 10 for
// a missing or null "size". (Lesson 032)
struct Options: Decodable {
    var color: String
    var size: Int

    init(from decoder: any Decoder) throws {
        todo()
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
    todo()
}

// 11. Decode Weather from JSON shaped like
// {"location": {"city": "Oslo"}, "current": {"temp_c": -3.5}}. (Lesson 033)
struct Weather: Decodable {
    var city: String
    var temperature: Double

    init(from decoder: any Decoder) throws {
        todo()
    }
}

// 12. Encode and decode a Pair as a two-number JSON array, [a, b].
// (Lesson 034)
struct Pair: Codable, Equatable {
    var a: Int
    var b: Int

    init(a: Int, b: Int) { (self.a, self.b) = (a, b) }

    func encode(to encoder: any Encoder) throws {
        todo()
    }

    init(from decoder: any Decoder) throws {
        todo()
    }
}

// 13. Encode and decode a Temperature as text such as "21.5C". Decoding
// throws an error if the text does not end in "C" or the rest is not a
// number. (Lesson 034)
struct Temperature: Codable, Equatable {
    var celsius: Double

    init(celsius: Double) { self.celsius = celsius }

    func encode(to encoder: any Encoder) throws {
        todo()
    }

    init(from decoder: any Decoder) throws {
        todo()
    }
}

// 14. Decode a JSON array of priority names, keeping only the ones Priority
// knows, in order. Return an empty array if it is not an array of strings.
// (Lesson 035)
enum Priority: String, Codable {
    case low, normal, high
}

func knownPriorities(_ text: String) -> [Priority] {
    todo()
}

// 15. Encode and decode a Size: "small" and "large" are text, and a custom
// size is a plain number. (Lesson 035)
enum Size: Codable, Equatable {
    case small, large
    case custom(Int)

    init(from decoder: any Decoder) throws {
        todo()
    }

    func encode(to encoder: any Encoder) throws {
        todo()
    }
}

// 16. Decode a Payment from {"method": "card", "last4": "4242"} or
// {"method": "cash"}. Any other method throws an error. (Lesson 036)
enum Payment: Decodable, Equatable {
    case card(last4: String)
    case cash

    init(from decoder: any Decoder) throws {
        todo()
    }
}

// 17. Try to decode a Movie, and describe the result: "ok", "missing KEY",
// "wrong type for KEY" or "not JSON". (Lesson 037)
func diagnose(_ text: String) -> String {
    todo()
}

// 18. Try to decode an array of movies. If it fails, return the coding path
// of the problem, joined with ".", such as "Index 1.year". Return "" if it
// decodes. (Lesson 037)
func problemPath(_ text: String) -> String {
    todo()
}

// 19. Encode the movie as an XML property list, as text. (Lesson 038)
func plistXML(_ movie: Movie) -> String {
    todo()
}

// 20. Encode the movie as a binary property list and decode it again.
// (Lesson 038)
func plistRoundTrip(_ movie: Movie) -> Movie? {
    todo()
}

// 21. Return the keys of a JSON object, sorted, using JSONSerialization.
// Return an empty array if the text is not a JSON object. (Lesson 039)
func topLevelKeys(_ text: String) -> [String] {
    todo()
}

// 22. Follow the keys through nested JSON objects and return the whole
// number found there, or nil if any step is missing or it is not a whole
// number. Use JSONSerialization. (Lesson 039)
func number(at path: [String], in text: String) -> Int? {
    todo()
}

// 23. Finish the Trimmed property wrapper: it decodes a string with the
// spaces and newlines at both ends removed, and encodes it as plain text.
// (Lesson 040)
@propertyWrapper
struct Trimmed: Codable {
    var wrappedValue: String

    init(wrappedValue: String) { self.wrappedValue = wrappedValue }

    init(from decoder: any Decoder) throws {
        todo()
    }

    func encode(to encoder: any Encoder) throws {
        todo()
    }
}

struct Signup: Codable {
    @Trimmed var email: String
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "json") {
    expect(json(Movie(title: "Alien", year: 1979)), #"{"title":"Alien","year":1979}"#)
    expect(json([3, 1]), "[3,1]")
}

check(2, "scores") {
    expect(scores(#"{"ann": 3, "bo": 5}"#), ["ann": 3, "bo": 5])
    expect(scores(#"{"ann": "three"}"#), nil)
    expect(scores("[1, 2]"), nil)
}

check(3, "movies") {
    expect(movies(#"[{"title": "Alien", "year": 1979}, {"title": "Heat", "year": 1995, "rating": 8}]"#),
           [Movie(title: "Alien", year: 1979), Movie(title: "Heat", year: 1995)])
    expect(movies(#"[{"title": "Alien"}]"#), [])
}

check(4, "Track") {
    let track = try? JSONDecoder().decode(Track.self, from: Data(#"{"track_name": "Intro", "duration_ms": 95000}"#.utf8))
    expect(track?.name, "Intro")
    expect(track?.seconds, 95)
}

check(5, "decodeSnakeCase") {
    struct Customer: Decodable, Equatable {
        var firstName: String
        var postCode: String
    }
    expect(decodeSnakeCase(Customer.self, from: #"{"first_name": "Ada", "post_code": "W1"}"#), Customer(firstName: "Ada", postCode: "W1"))
    expect(decodeSnakeCase(Customer.self, from: #"{"first_name": "Ada"}"#), nil)
}

check(6, "snakeCaseJSON") {
    struct Login: Encodable {
        var userName = "ada"
        var lastSeenDay = 3
    }
    expect(snakeCaseJSON(Login()), #"{"last_seen_day":3,"user_name":"ada"}"#)
}

check(7, "meeting") {
    let m = meeting(#"{"title": "Plan", "at": "2026-07-14T09:30:00Z"}"#)
    expect(m?.title, "Plan")
    expect(m?.at, Date(timeIntervalSince1970: 1_784_021_400))
    expect(meeting(#"{"title": "Plan", "at": 1784021400}"#) == nil, true)
}

check(8, "unixJSON") {
    expect(unixJSON(Meeting(title: "Plan", at: Date(timeIntervalSince1970: 1_784_021_400))), #"{"at":1784021400,"title":"Plan"}"#)
}

check(9, "Options") {
    let full = try? JSONDecoder().decode(Options.self, from: Data(#"{"color": "red", "size": 4}"#.utf8))
    expect(full?.color, "red")
    expect(full?.size, 4)
    let empty = try? JSONDecoder().decode(Options.self, from: Data(#"{"color": null}"#.utf8))
    expect(empty?.color, "black")
    expect(empty?.size, 10)
}

check(10, "countWithPhone") {
    expect(countWithPhone(#"[{"name": "a", "phone": "1"}, {"name": "b"}, {"name": "c", "phone": null}, {"name": "d", "phone": "2"}]"#), 2)
    expect(countWithPhone("nonsense"), 0)
}

check(11, "Weather") {
    let w = try? JSONDecoder().decode(Weather.self, from: Data(#"{"location": {"city": "Oslo"}, "current": {"temp_c": -3.5}}"#.utf8))
    expect(w?.city, "Oslo")
    expect(w?.temperature, -3.5)
}

check(12, "Pair") {
    let encoded = try? JSONEncoder().encode(Pair(a: 3, b: 4))
    expect(encoded.map { String(decoding: $0, as: UTF8.self) }, "[3,4]")
    expect(try? JSONDecoder().decode(Pair.self, from: Data("[7, 8]".utf8)), Pair(a: 7, b: 8))
}

check(13, "Temperature") {
    let encoded = try? JSONEncoder().encode([Temperature(celsius: 21.5)])
    expect(encoded.map { String(decoding: $0, as: UTF8.self) }, #"["21.5C"]"#)
    expect(try? JSONDecoder().decode(Temperature.self, from: Data(#""-4.0C""#.utf8)), Temperature(celsius: -4))
    expect(try? JSONDecoder().decode(Temperature.self, from: Data(#""70F""#.utf8)), nil)
}

check(14, "knownPriorities") {
    expect(knownPriorities(#"["high", "urgent", "low"]"#), [.high, .low])
    expect(knownPriorities("{}"), [])
}

check(15, "Size") {
    expect(try? JSONDecoder().decode([Size].self, from: Data(#"["small", 42, "large"]"#.utf8)), [.small, .custom(42), .large])
    expect(try? JSONDecoder().decode(Size.self, from: Data(#""huge""#.utf8)), nil)
    let encoded = try? JSONEncoder().encode([Size.large, .custom(7)])
    expect(encoded.map { String(decoding: $0, as: UTF8.self) }, #"["large",7]"#)
}

check(16, "Payment") {
    let decoder = JSONDecoder()
    expect(try? decoder.decode(Payment.self, from: Data(#"{"method": "card", "last4": "4242"}"#.utf8)), .card(last4: "4242"))
    expect(try? decoder.decode(Payment.self, from: Data(#"{"method": "cash"}"#.utf8)), .cash)
    expect(try? decoder.decode(Payment.self, from: Data(#"{"method": "shells"}"#.utf8)), nil)
}

check(17, "diagnose") {
    expect(diagnose(#"{"title": "Heat", "year": 1995}"#), "ok")
    expect(diagnose(#"{"year": 1995}"#), "missing title")
    expect(diagnose(#"{"title": "Heat", "year": "1995"}"#), "wrong type for year")
    expect(diagnose(#"{"title": "#), "not JSON")
}

check(18, "problemPath") {
    expect(problemPath(#"[{"title": "Heat", "year": 1995}]"#), "")
    expect(problemPath(#"[{"title": "Heat", "year": 1995}, {"title": "Up", "year": "2009"}]"#), "Index 1.year")
    expect(problemPath(#"[{"title": "Heat", "year": 1995}, {"title": "Up"}]"#), "Index 1.year")
}

check(19, "plistXML") {
    let xml = plistXML(Movie(title: "Alien", year: 1979))
    expect(xml.contains("<string>Alien</string>"), "the title should be a <string>")
    expect(xml.contains("<integer>1979</integer>"), "the year should be an <integer>")
}

check(20, "plistRoundTrip") {
    expect(plistRoundTrip(Movie(title: "Alien", year: 1979)), Movie(title: "Alien", year: 1979))
}

check(21, "topLevelKeys") {
    expect(topLevelKeys(#"{"b": 1, "a": [2], "c": {"d": 3}}"#), ["a", "b", "c"])
    expect(topLevelKeys("[1, 2]"), [])
}

check(22, "number") {
    let text = #"{"meta": {"stats": {"stars": 42, "name": "x"}}}"#
    expect(number(at: ["meta", "stats", "stars"], in: text), 42)
    expect(number(at: ["meta", "stats", "name"], in: text), nil)
    expect(number(at: ["meta", "missing"], in: text), nil)
}

check(23, "Trimmed") {
    let signup = try? JSONDecoder().decode(Signup.self, from: Data(#"{"email": "  ada@example.com\n"}"#.utf8))
    expect(signup?.email, "ada@example.com")
    let encoded = try? JSONEncoder().encode(Signup(email: "bo@example.com"))
    expect(encoded.map { String(decoding: $0, as: UTF8.self) }, #"{"email":"bo@example.com"}"#)
}

finish()
