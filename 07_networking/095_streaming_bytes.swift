// 095: Streaming responses
//
// Some servers send their answer bit by bit and keep the connection open:
// log tails, live events, text being generated. With `bytes(for:)` you can
// handle each piece the moment it arrives, rather than wait for the end. Its
// `.lines` gives whole lines, which is how line-based streams are read.
//
// Run: ./run 95

import Foundation
import NetSupport

let server = TestServer()
// Five lines, one every 20 ms, sent with chunked encoding. The response
// also says "X-Content-Type-Options: nosniff"; without it, URLSession holds
// back the start of a text reply to guess its type, and the first lines
// would arrive late, all together (see Response.stream in NetSupport).
server.get("/events") { _ in
    .stream([
        "event: start\n",
        "data: 1\n",
        "data: 2\n",
        "data: 3\n",
        "event: end\n",
    ], every: .milliseconds(20))
}
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)
let clock = ContinuousClock()

let start = clock.now
let (bytes, response) = try await session.bytes(for: URLRequest(url: server.url("/events")))
print((response as? HTTPURLResponse)?.statusCode ?? 0) // 200
print(response.expectedContentLength) // -1: a stream has no known length

var firstLineAt: Duration?
var total = 0
for try await line in bytes.lines {
    if firstLineAt == nil { firstLineAt = clock.now - start }
    if line.hasPrefix("data: "), let value = Int(line.dropFirst(6)) {
        total += value
        print("got \(value), running total \(total)")
    } else {
        print(line)
    }
}
// event: start, got 1, running total 1, got 2, ..., event: end
let wholeTime = clock.now - start

// The first line arrived long before the stream was over.
print(firstLineAt! < wholeTime - .milliseconds(50)) // true

// data(for:) on the same URL would work too, but would only return once
// all five lines were in.
let (all, _) = try await session.data(from: server.url("/events"))
print(String(decoding: all, as: UTF8.self).split(separator: "\n").count) // 5

// TRY IT: stop reading as soon as "data: 2" arrives. What happens to the
// rest of the stream?
