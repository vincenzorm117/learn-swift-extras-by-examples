// 028: Decoding JSON
//
// JSONDecoder goes the other way: from JSON bytes to a Swift value. You say
// which type you expect, and the decoder checks that the JSON has every
// property with the right type. Extra keys in the JSON are ignored. If
// something is missing or wrong, decoding throws (lesson 037 reads the error).
//
// Run: ./run 28

import Foundation

struct Book: Codable {
    var title: String
    var pages: Int
    var price: Double
}

let json = """
{"title": "Dune", "pages": 412, "price": 9.99, "publisher": "Chilton"}
"""

let decoder = JSONDecoder()
let book = try decoder.decode(Book.self, from: Data(json.utf8))
print(book.title, book.pages, book.price) // Dune 412 9.99

// A JSON array becomes a Swift array.
let list = """
[{"title": "Emma", "pages": 474, "price": 4.5},
 {"title": "Ulysses", "pages": 730, "price": 12}]
"""
let books = try decoder.decode([Book].self, from: Data(list.utf8))
print(books.map(\.title)) // ["Emma", "Ulysses"]
print(books[1].price) // 12.0: a whole number is fine for a Double

// Plain values at the top level work too.
print(try decoder.decode([String: Int].self, from: Data(#"{"a": 1, "b": 2}"#.utf8)).count) // 2

// A string where a number should be is an error, not a guess.
let wrong = #"{"title": "Dune", "pages": "many", "price": 9.99}"#
do {
    _ = try decoder.decode(Book.self, from: Data(wrong.utf8))
} catch {
    print("could not decode") // could not decode
}

// Decodable is enough for types that are only ever read.
struct Reply: Decodable {
    var ok: Bool
}
print(try decoder.decode(Reply.self, from: Data(#"{"ok": true}"#.utf8)).ok) // true

// TRY IT: decode a Book whose JSON has no "price". What happens?
