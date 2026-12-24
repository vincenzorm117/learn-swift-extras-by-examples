// 007: UUID
//
// A UUID is a 128-bit value that is, in practice, unique: two calls to UUID()
// will never give the same one. That makes it a good identifier for records
// that are made in many places at once, with no central counter to ask.
//
// Run: ./run 7

import Foundation

let id = UUID()
print(id) // random each run, such as 5A1C0E2F-8D3B-4C6E-9F70-1B2A3C4D5E6F
print(id.uuidString.count) // 36: 32 hex digits and 4 dashes

// Reading one back from text. Bad text gives nil.
let fixed = UUID(uuidString: "E621E1F8-C36C-495A-93FC-0C247A3E6E5F")!
print(fixed) // E621E1F8-C36C-495A-93FC-0C247A3E6E5F
print(UUID(uuidString: "not-a-uuid") as Any) // nil

// Lower case is accepted, and the result compares equal.
let lower = UUID(uuidString: "e621e1f8-c36c-495a-93fc-0c247a3e6e5f")!
print(lower == fixed) // true

// UUID is Hashable, so it works as a dictionary key or in a Set. It is the
// usual type for the `id` that the Identifiable protocol asks for.
struct Note: Identifiable {
    let id = UUID()
    let text: String
}
let notes = [Note(text: "milk"), Note(text: "bread")]
let byID = Dictionary(uniqueKeysWithValues: notes.map { ($0.id, $0) })
print(byID[notes[1].id]!.text) // bread
print(notes[0].id == notes[1].id) // false

// TRY IT: make 1000 UUIDs, put them in a Set, and check the count.
