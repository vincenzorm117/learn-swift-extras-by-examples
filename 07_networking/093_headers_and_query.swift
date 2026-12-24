// 093: Headers and query items
//
// Query items, after the ? in a URL, say what you want: a page, a search
// term, a filter. Headers carry information about the request itself: who
// you are (Authorization), what you accept (Accept), which version of the
// app is asking. Headers that every request needs can be set once, on the
// session's configuration.
//
// Run: ./run 93

import Foundation
import NetSupport

let fruits = ["apple", "apricot", "banana", "blueberry", "cherry", "date", "fig"]

let server = TestServer()
server.get("/fruits") { request in
    // Only callers with the right token may search.
    guard request.header("Authorization") == "Bearer letmein" else {
        return .text("who are you?", status: 401)
    }
    let prefix = request.query["prefix"] ?? ""
    let limit = Int(request.query["limit"] ?? "") ?? 100
    let found = fruits.filter { $0.hasPrefix(prefix) }.prefix(limit)
    return .json(Array(found))
        .header("X-Total-Count", String(fruits.count))
}
server.get("/echo-headers") { request in
    // Sends back the headers whose names start with "x-".
    .json(request.headers.filter { $0.key.hasPrefix("x-") })
}
try await server.start()
defer { server.stop() }

// Headers for every request from this session.
let configuration = URLSessionConfiguration.ephemeral
configuration.httpAdditionalHeaders = ["X-App-Version": "1.4"]
let session = URLSession(configuration: configuration)

func search(prefix: String, limit: Int, token: String?) async throws -> (Int, String) {
    let url = server.url("/fruits").appending(queryItems: [
        URLQueryItem(name: "prefix", value: prefix),
        URLQueryItem(name: "limit", value: String(limit)),
    ])
    var request = URLRequest(url: url)
    if let token {
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    }
    let (data, response) = try await session.data(for: request)
    let http = response as! HTTPURLResponse
    if let total = http.value(forHTTPHeaderField: "X-Total-Count") {
        print("total on server: \(total)")
    }
    return (http.statusCode, String(decoding: data, as: UTF8.self))
}

print(try await search(prefix: "a", limit: 10, token: "letmein"))
// total on server: 7
// (200, "[\"apple\",\"apricot\"]")
print(try await search(prefix: "b", limit: 1, token: "letmein"))
// total on server: 7
// (200, "[\"banana\"]")
print(try await search(prefix: "a", limit: 10, token: nil))
// (401, "who are you?")

// The session's header and the request's own headers are both sent.
var request = URLRequest(url: server.url("/echo-headers"))
request.setValue("abc-123", forHTTPHeaderField: "X-Request-ID")
let (data, _) = try await session.data(for: request)
print(String(decoding: data, as: UTF8.self)) // {"x-app-version":"1.4","x-request-id":"abc-123"}

// TRY IT: add a query item "sort=desc" and make the server reverse the
// order when it sees it.
