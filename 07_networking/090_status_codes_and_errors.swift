// 090: Status codes and errors
//
// Two different things can go wrong. If the server cannot be reached at
// all, URLSession throws a URLError. But if the server answers with 404 or
// 500, that still counts as an answer: nothing is thrown, and you must look
// at the status code yourself. 2xx means success, 4xx a mistake in the
// request, 5xx a problem on the server.
//
// Run: ./run 90

import Foundation
import NetSupport

let server = TestServer()
server.get("/ok") { _ in .text("fine") }
server.get("/missing") { _ in .text("no such thing", status: 404) }
server.get("/broken") { _ in .status(500) }
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

// An error of our own for answers that are not a success.
struct HTTPError: Error {
    let status: Int
}

// Fetches text, and throws HTTPError for anything but 2xx.
func fetchText(_ path: String) async throws -> String {
    let (data, response) = try await session.data(from: server.url(path))
    guard let http = response as? HTTPURLResponse else {
        throw URLError(.badServerResponse)
    }
    guard (200..<300).contains(http.statusCode) else {
        throw HTTPError(status: http.statusCode)
    }
    return String(decoding: data, as: UTF8.self)
}

for path in ["/ok", "/missing", "/broken"] {
    do {
        print(try await fetchText(path))
    } catch let error as HTTPError {
        print("\(path): status \(error.status), \(HTTPURLResponse.localizedString(forStatusCode: error.status))")
    }
}
// fine
// /missing: status 404, not found
// /broken: status 500, internal server error

// Now a server that is not there: stop a second one and try to reach it.
let gone = TestServer()
try await gone.start()
let deadURL = gone.url("/anything")
gone.stop()

do {
    _ = try await session.data(from: deadURL)
} catch let error as URLError {
    // URLError has a code to switch on.
    switch error.code {
    case .cannotConnectToHost: print("cannot connect") // cannot connect
    case .notConnectedToInternet: print("offline")
    case .timedOut: print("timed out")
    default: print("other error: \(error.code)")
    }
}

// A bad URL fails before anything is sent.
do {
    _ = try await session.data(from: URL(string: "nothing://here")!)
} catch let error as URLError {
    print(error.code == .unsupportedURL) // true
}

// TRY IT: make fetchText throw a separate error for 4xx and for 5xx codes.
