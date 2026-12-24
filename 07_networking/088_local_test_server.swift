// 088: A local test server
//
// The rest of this section talks to a real HTTP server, but it must work
// offline. So each lesson starts its own tiny server, from the NetSupport
// module in this package, on 127.0.0.1, which is this computer only. You
// give it routes: a method, a path, and a function from Request to Response.
// Open NetSupport/NetSupport.swift to see how it works: it is short.
//
// Run: ./run 88

import Foundation
import NetSupport

let server = TestServer()

// A handler gets the request and returns a response. It is async, so it can
// take its time, and @Sendable, as requests come in on other threads.
server.get("/hello") { request in
    let name = request.query["name"] ?? "world"
    return .text("Hello, \(name)!")
}

server.get("/numbers") { _ in
    .text("one\ntwo\nthree")
}

// JSON responses are encoded for you, with sorted keys.
struct Status: Codable { let ok: Bool; let version: Int }
server.get("/status") { _ in
    .json(Status(ok: true, version: 3))
}

try await server.start() // listens at a free port, and returns once ready
defer { server.stop() }

print(server.baseURL.host() ?? "") // 127.0.0.1
print(server.port > 0)              // true: the port changes from run to run

// URL.lines (lesson 085) works for web addresses too, so we can already read
// from the server. The next lesson does this properly with URLSession.
for try await line in server.url("/hello?name=Ada").lines {
    print(line) // Hello, Ada!
}
for try await line in server.url("/numbers").lines {
    print(line, terminator: " ") // one two three
}
print()
for try await line in server.url("/status").lines {
    print(line) // {"ok":true,"version":3}
}

// A path with no route gets a 404. URL.lines treats that as a failure and
// throws, as it cannot tell you the status code. Lesson 090 shows how
// URLSession reports it instead.
do {
    for try await line in server.url("/nowhere").lines {
        print(line)
    }
} catch let error as URLError {
    print(error.code == .badServerResponse) // true
}

// TRY IT: add a route "/time" that returns the current date as text.
