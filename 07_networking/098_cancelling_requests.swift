// 098: Cancelling requests
//
// URLSession's async methods take part in task cancellation (lesson 059).
// Cancel the task that is waiting for a request, and the request itself is
// stopped and throws URLError.cancelled. Structured concurrency then gives
// you useful patterns for free, such as asking two servers and keeping the
// first answer.
//
// Run: ./run 98

import Foundation
import NetSupport

let server = TestServer()
server.get("/slow") { _ in Response.text("slow answer").delayed(by: .milliseconds(300)) }
server.get("/mirror-a") { _ in Response.text("from mirror A").delayed(by: .milliseconds(200)) }
server.get("/mirror-b") { _ in Response.text("from mirror B").delayed(by: .milliseconds(20)) }
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

func fetch(_ path: String) async throws -> String {
    let (data, _) = try await session.data(from: server.url(path))
    return String(decoding: data, as: UTF8.self)
}

// 1. Cancel a request part way through.
let clock = ContinuousClock()
let start = clock.now
let request = Task { try await fetch("/slow") }
try await Task.sleep(for: .milliseconds(30))
request.cancel()
do {
    _ = try await request.value
} catch let error as URLError {
    print(error.code == .cancelled) // true
}
print(clock.now - start < .milliseconds(250)) // true: we did not wait for the server

// 2. Ask two mirrors, keep the first answer, cancel the other.
let fastest = try await withThrowingTaskGroup(of: String.self) { group in
    group.addTask { try await fetch("/mirror-a") }
    group.addTask { try await fetch("/mirror-b") }
    let first = try await group.next()!
    group.cancelAll() // mirror A's request is stopped
    return first
}
print(fastest) // from mirror B

// 3. A search box: each new search cancels the one before.
@MainActor final class Searcher {
    private var current: Task<Void, Never>?
    private(set) var results: [String] = []

    func search(_ path: String) {
        current?.cancel() // the old search is no longer wanted
        current = Task {
            do {
                let answer = try await fetch(path)
                results.append(answer)
            } catch {
                results.append("cancelled \(path)")
            }
        }
    }

    func waitForCurrent() async { await current?.value }
}

let searcher = Searcher()
searcher.search("/slow")
try await Task.sleep(for: .milliseconds(10))
searcher.search("/mirror-b") // replaces the slow search
await searcher.waitForCurrent()
try await Task.sleep(for: .milliseconds(10)) // let the cancelled one note it
print(searcher.results) // ["cancelled /slow", "from mirror B"]

// TRY IT: give the searcher a short pause before each search starts, so that
// fast typing sends only the last search (a debounce, as in lesson 082).
