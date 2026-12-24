// 089: URLSession: fetching data
//
// URLSession sends requests and hands back the answers. `data(for:)` sends a
// URLRequest and returns the body as Data, along with a URLResponse. For HTTP
// the response is really an HTTPURLResponse, which has the status code and
// headers. These lessons use an ephemeral session: it keeps no cache, cookies
// or credentials on disk, so each run starts clean.
//
// Run: ./run 89

import Foundation
import NetSupport

let server = TestServer()
server.get("/greeting") { _ in
    .text("Hello from the server")
        .header("X-Server", "NetSupport")
}
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

let request = URLRequest(url: server.url("/greeting"))
let (data, response) = try await session.data(for: request)

print(String(decoding: data, as: UTF8.self)) // Hello from the server
print(data.count)                            // 21

// Cast to HTTPURLResponse to see the HTTP details.
if let http = response as? HTTPURLResponse {
    print(http.statusCode)                              // 200
    print(http.value(forHTTPHeaderField: "x-server") ?? "") // NetSupport
    print(http.mimeType ?? "")                          // text/plain
    print(http.textEncodingName ?? "")                  // utf-8
}

// For a simple GET, data(from:) takes the URL directly.
let (more, _) = try await session.data(from: server.url("/greeting"))
print(more == data) // true

// URLSession.shared also exists, for quick work. It shares one cache and
// one set of cookies across the whole program, so a session of your own is
// tidier when you want control.

// The call is async: it can only be made where awaiting is allowed.
func fetchNow() {
    // let result = try? session.data(for: request) // ERROR: 'async' call in a function that does not support concurrency
}
fetchNow()

// TRY IT: add a route "/shout" that returns its "text" query item in upper
// case, and fetch it.
