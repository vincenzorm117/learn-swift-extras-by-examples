// 091: GET JSON
//
// Most web APIs answer in JSON. Fetching it is two steps you have already
// seen: get the Data with URLSession, then decode it with JSONDecoder into
// a Decodable type (section 3). Check the status code before decoding: an
// error page is rarely the JSON you expect.
//
// Run: ./run 91

import Foundation
import NetSupport

struct Book: Codable, Sendable {
    let id: Int
    let title: String
    let publishedYear: Int
}

let library = [
    Book(id: 1, title: "The Swift Programming Language", publishedYear: 2014),
    Book(id: 2, title: "Structure and Interpretation", publishedYear: 1985),
]

let server = TestServer()
server.get("/books") { _ in .json(library) }
server.get("/books/1") { _ in .json(library[0]) }
// A server that names its keys in snake_case, as many do:
server.get("/legacy/books/2") { _ in
    .text(#"{"id": 2, "title": "Structure and Interpretation", "published_year": 1985}"#)
}
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

// One generic function for any Decodable type.
func getJSON<T: Decodable>(_ type: T.Type, from url: URL, decoder: JSONDecoder = JSONDecoder()) async throws -> T {
    let (data, response) = try await session.data(from: url)
    guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
        throw URLError(.badServerResponse)
    }
    return try decoder.decode(T.self, from: data)
}

let books = try await getJSON([Book].self, from: server.url("/books"))
for book in books {
    print("\(book.id): \(book.title) (\(book.publishedYear))")
}
// 1: The Swift Programming Language (2014)
// 2: Structure and Interpretation (1985)

let first = try await getJSON(Book.self, from: server.url("/books/1"))
print(first.title) // The Swift Programming Language

// Decoder settings from section 3 apply as usual.
let snake = JSONDecoder()
snake.keyDecodingStrategy = .convertFromSnakeCase
let legacy = try await getJSON(Book.self, from: server.url("/legacy/books/2"), decoder: snake)
print(legacy.publishedYear) // 1985

// Decoding the wrong shape throws a DecodingError, not a network error.
do {
    _ = try await getJSON(Book.self, from: server.url("/books")) // an array, not one book
} catch is DecodingError {
    print("not a single book") // not a single book
}

// TRY IT: add a route "/books/count" that returns {"count": 2}, and decode it
// into a small struct.
