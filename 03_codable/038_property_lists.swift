// 038: Property lists
//
// A property list is Apple's format for settings and small documents, such
// as an app's Info.plist. It holds the same kinds of values as JSON, plus
// dates and raw data. The same Codable types work with PropertyListEncoder
// and PropertyListDecoder, as XML text or as a compact binary form.
//
// Run: ./run 38

import Foundation

struct Config: Codable {
    var name: String
    var retries: Int
    var created: Date
    var key: Data
}

let config = Config(name: "demo", retries: 3, created: Date(timeIntervalSince1970: 0), key: Data([1, 2, 3]))

let encoder = PropertyListEncoder()
encoder.outputFormat = .xml
let xml = try encoder.encode(config)
print(String(decoding: xml, as: UTF8.self))
// <?xml version="1.0" encoding="UTF-8"?>
// <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
// <plist version="1.0">
// <dict>
//     <key>created</key>
//     <date>1970-01-01T00:00:00Z</date>
//     <key>key</key>
//     <data>
//     AQID
//     </data>
//     <key>name</key>
//     <string>demo</string>
//     <key>retries</key>
//     <integer>3</integer>
// </dict>
// </plist>
// (indented with tabs; the Data is written as base64)

// The binary form is smaller and quicker to read, but not meant for people.
encoder.outputFormat = .binary
let binary = try encoder.encode(config)
print(xml.count, binary.count) // 364 103

// Decoding reads either form.
let back = try PropertyListDecoder().decode(Config.self, from: binary)
print(back.name, back.retries, back.created, Array(back.key)) // demo 3 1970-01-01 00:00:00 +0000 [1, 2, 3]

// Without a Codable type, PropertyListSerialization gives plain dictionaries.
let plain = try PropertyListSerialization.propertyList(from: xml, format: nil) as! [String: Any]
print(plain["retries"] as! Int) // 3

// TRY IT: write the XML form to a file and open it in a text editor.
