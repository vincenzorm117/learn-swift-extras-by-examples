// 033: Nested containers
//
// JSON from an API is often more deeply nested than the type you want. Rather
// than copying its shape with extra types, decode by hand: a nested container
// reaches inside an object, and an unkeyed container walks through an array.
//
// Run: ./run 33

import Foundation

let json = """
{
  "id": 42,
  "user": { "name": "Ada", "contact": { "email": "ada@example.com" } },
  "scores": [ [1, 7], [2, 9] ]
}
"""

// A flat type, filled from the nested JSON.
struct Entry: Decodable {
    var id: Int
    var name: String
    var email: String
    var bestScore: Int

    enum TopKeys: String, CodingKey { case id, user, scores }
    enum UserKeys: String, CodingKey { case name, contact }
    enum ContactKeys: String, CodingKey { case email }

    init(from decoder: any Decoder) throws {
        let top = try decoder.container(keyedBy: TopKeys.self)
        id = try top.decode(Int.self, forKey: .id)

        let user = try top.nestedContainer(keyedBy: UserKeys.self, forKey: .user)
        name = try user.decode(String.self, forKey: .name)
        let contact = try user.nestedContainer(keyedBy: ContactKeys.self, forKey: .contact)
        email = try contact.decode(String.self, forKey: .email)

        // An array of [round, score] pairs: keep the highest score.
        var scores = try top.nestedUnkeyedContainer(forKey: .scores)
        var best = 0
        while !scores.isAtEnd {
            var pair = try scores.nestedUnkeyedContainer()
            _ = try pair.decode(Int.self) // the round number, not needed
            best = max(best, try pair.decode(Int.self))
        }
        bestScore = best
    }
}

let entry = try JSONDecoder().decode(Entry.self, from: Data(json.utf8))
print(entry.id, entry.name, entry.email, entry.bestScore) // 42 Ada ada@example.com 9

// TRY IT: also keep the number of rounds in a property `rounds`.
