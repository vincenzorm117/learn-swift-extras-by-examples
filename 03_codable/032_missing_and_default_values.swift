// 032: Missing values and defaults
//
// An optional property may be missing from the JSON, or be null; either way
// it decodes as nil, and nil is left out when encoding. A non-optional
// property must be there. To fall back to a default instead, write
// init(from:) yourself and use decodeIfPresent.
//
// Run: ./run 32

import Foundation

struct Profile: Codable {
    var name: String
    var bio: String?
}

let decoder = JSONDecoder()
let missing = try decoder.decode(Profile.self, from: Data(#"{"name": "Ada"}"#.utf8))
let null = try decoder.decode(Profile.self, from: Data(#"{"name": "Ada", "bio": null}"#.utf8))
print(missing.bio as Any, null.bio as Any) // nil nil

// nil is left out of the JSON entirely.
print(String(decoding: try JSONEncoder().encode(missing), as: UTF8.self)) // {"name":"Ada"}

// A default value on the property is NOT used when decoding: the key must
// still be there.
struct Settings: Codable {
    var volume = 5
}
do {
    _ = try decoder.decode(Settings.self, from: Data("{}".utf8))
} catch {
    print("volume is missing") // volume is missing
}

// To use a default, decode it yourself. decodeIfPresent gives nil when the
// key is missing or null.
struct Preferences: Codable {
    var theme: String
    var fontSize: Int

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        theme = try container.decodeIfPresent(String.self, forKey: .theme) ?? "light"
        fontSize = try container.decodeIfPresent(Int.self, forKey: .fontSize) ?? 14
    }
}
let prefs = try decoder.decode(Preferences.self, from: Data(#"{"theme": "dark"}"#.utf8))
print(prefs.theme, prefs.fontSize) // dark 14

// TRY IT: give Preferences a `language` with the default "en".
