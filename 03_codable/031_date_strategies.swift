// 031: Dates in JSON
//
// JSON has no date type, so a date is written as a number or a string. By
// default a Date is encoded as seconds since 2001, which almost no other
// program expects. A date strategy picks the format: ISO 8601 text, seconds
// since 1970, or your own.
//
// Run: ./run 31

import Foundation

struct Event: Codable {
    var name: String
    var start: Date
}

let event = Event(name: "Launch", start: Date(timeIntervalSince1970: 1_784_021_400))
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys

print(String(decoding: try encoder.encode(event), as: UTF8.self))
// {"name":"Launch","start":805714200}: seconds since 2001

encoder.dateEncodingStrategy = .iso8601
print(String(decoding: try encoder.encode(event), as: UTF8.self))
// {"name":"Launch","start":"2026-07-14T09:30:00Z"}

encoder.dateEncodingStrategy = .secondsSince1970
print(String(decoding: try encoder.encode(event), as: UTF8.self))
// {"name":"Launch","start":1784021400}

// Decoding must use the same strategy as the JSON.
let decoder = JSONDecoder()
decoder.dateDecodingStrategy = .iso8601
let json = #"{"name": "Party", "start": "2026-12-31T20:00:00Z"}"#
print(try decoder.decode(Event.self, from: Data(json.utf8)).start) // 2026-12-31 20:00:00 +0000

// A custom strategy for any other layout, here "2026-12-31".
let dayOnly = Date.ParseStrategy(
    format: "\(year: .defaultDigits)-\(month: .twoDigits)-\(day: .twoDigits)",
    locale: Locale(identifier: "en_US"),
    timeZone: TimeZone(identifier: "UTC")!
)
decoder.dateDecodingStrategy = .custom { decoder in
    let text = try decoder.singleValueContainer().decode(String.self)
    return try Date(text, strategy: dayOnly)
}
let plain = #"{"name": "Holiday", "start": "2026-12-25"}"#
print(try decoder.decode(Event.self, from: Data(plain.utf8)).start) // 2026-12-25 00:00:00 +0000

// TRY IT: encode the event with .millisecondsSince1970.
