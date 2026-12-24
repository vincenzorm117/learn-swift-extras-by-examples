// 097: A small API client
//
// Rather than build requests all over a program, wrap the API in one type.
// It knows the base URL and the session, builds each request, checks the
// status, decodes the JSON, and turns failures into a small error enum of its
// own. The rest of the program then calls plain async methods, and tests can
// point the client at a test server, as here.
//
// Run: ./run 97

import Foundation
import NetSupport
import Synchronization

// The API's types.
struct Note: Codable, Sendable, Equatable {
    let id: Int
    var text: String
}

struct NewNote: Codable, Sendable {
    let text: String
}

// The client.
struct NotesClient: Sendable {
    enum Failure: Error, Equatable {
        case notFound
        case rejected(String)       // the server said our request was wrong
        case server(status: Int)    // the server had a problem
        case badData                // the reply was not what we expected
    }

    let baseURL: URL
    let session: URLSession

    func all() async throws -> [Note] {
        try await send("GET", "notes")
    }

    func note(id: Int) async throws -> Note {
        try await send("GET", "notes/\(id)")
    }

    func add(_ text: String) async throws -> Note {
        try await send("POST", "notes", body: NewNote(text: text))
    }

    // Everything above goes through here.
    private func send<Reply: Decodable>(_ method: String, _ path: String, body: (some Encodable)? = nil as NewNote?) async throws -> Reply {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONEncoder().encode(body)
        }

        let (data, response) = try await session.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        switch status {
        case 200..<300:
            guard let reply = try? JSONDecoder().decode(Reply.self, from: data) else {
                throw Failure.badData
            }
            return reply
        case 404:
            throw Failure.notFound
        case 400..<500:
            throw Failure.rejected(String(decoding: data, as: UTF8.self))
        default:
            throw Failure.server(status: status)
        }
    }
}

// A test server that behaves like the real API.
let notes = Mutex<[Note]>([Note(id: 1, text: "first note")])
let server = TestServer()
server.get("/notes") { _ in .json(notes.withLock { $0 }) }
server.get("/notes/1") { _ in .json(notes.withLock { $0[0] }) }
server.post("/notes") { request in
    guard let new = try? request.decode(NewNote.self) else { return .text("bad JSON", status: 400) }
    guard new.text.count <= 20 else { return .text("note too long", status: 400) }
    let note = notes.withLock { list in
        let note = Note(id: list.count + 1, text: new.text)
        list.append(note)
        return note
    }
    return .json(note, status: 201)
}
try await server.start()
defer { server.stop() }

let client = NotesClient(baseURL: server.baseURL, session: URLSession(configuration: .ephemeral))

print(try await client.note(id: 1).text) // first note
let added = try await client.add("buy bread")
print(added) // Note(id: 2, text: "buy bread")
print(try await client.all().map(\.text)) // ["first note", "buy bread"]

// Failures arrive as the client's own errors, easy to switch over.
do {
    _ = try await client.note(id: 99) // no route for this one: 404
} catch NotesClient.Failure.notFound {
    print("no such note") // no such note
}
do {
    _ = try await client.add(String(repeating: "a", count: 30))
} catch let failure as NotesClient.Failure {
    print(failure) // rejected("note too long")
}

// TRY IT: add `func delete(id: Int) async throws` to the client, and a
// DELETE route to the server.
