// 030: Key strategies
//
// Many web APIs use snake_case keys such as "first_name", while Swift uses
// camelCase. Rather than writing CodingKeys for every type, set a key strategy
// on the decoder or encoder, and it converts every key on the way.
//
// Run: ./run 30

import Foundation

struct Account: Codable {
    var firstName: String
    var lastLoginAt: String
    var isAdmin: Bool
}

let json = #"{"first_name": "Grace", "last_login_at": "yesterday", "is_admin": true}"#

let decoder = JSONDecoder()
decoder.keyDecodingStrategy = .convertFromSnakeCase
let account = try decoder.decode(Account.self, from: Data(json.utf8))
print(account.firstName, account.lastLoginAt, account.isAdmin) // Grace yesterday true

let encoder = JSONEncoder()
encoder.keyEncodingStrategy = .convertToSnakeCase
encoder.outputFormatting = .sortedKeys
print(String(decoding: try encoder.encode(account), as: UTF8.self))
// {"first_name":"Grace","is_admin":true,"last_login_at":"yesterday"}

// A custom strategy gets the path of keys and returns the key to use. This
// one turns "First-Name" into "firstName".
struct AnyKey: CodingKey {
    var stringValue: String
    var intValue: Int? { nil }
    init(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { nil }
}

let dashed = #"{"First-Name": "Alan", "Last-Login-At": "today", "Is-Admin": false}"#
decoder.keyDecodingStrategy = .custom { path in
    let parts = path.last!.stringValue.split(separator: "-")
    let first = parts[0].lowercased()
    let rest = parts.dropFirst().map { $0.prefix(1).uppercased() + $0.dropFirst().lowercased() }
    return AnyKey(stringValue: ([first] + rest).joined())
}
print(try decoder.decode(Account.self, from: Data(dashed.utf8)).firstName) // Alan

// TRY IT: what does convertToSnakeCase make of a property called `userID`?
