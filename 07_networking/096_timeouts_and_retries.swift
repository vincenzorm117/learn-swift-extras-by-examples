// 096: Timeouts and retries
//
// A request that hangs is worse than one that fails, so give it a timeout:
// `timeoutInterval` on the request, in seconds. It is an idle timeout: it
// trips when no data arrives for that long, so a slow but steady download
// never hits it. For a deadline on the whole request, use the session's
// timeoutIntervalForResource, or withTimeout from lesson 060. When a timeout
// runs out you get URLError.timedOut. Some failures are worth another try, such as a timeout
// or a 503 (busy). Retry a few times, waiting longer after each failure, and
// never retry a request that would do harm if it ran twice.
//
// Run: ./run 96

import Foundation
import NetSupport
import Synchronization

let attempts = Atomic<Int>(0)

let server = TestServer()
server.get("/slow") { _ in
    Response.text("finally").delayed(by: .milliseconds(500))
}
// Busy for the first two calls, then fine.
server.get("/flaky") { _ in
    let attempt = attempts.add(1, ordering: .relaxed).newValue
    return attempt < 3 ? .text("busy, try later", status: 503) : .text("ok on attempt \(attempt)")
}
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

// 1. A timeout much shorter than the server's delay.
var slow = URLRequest(url: server.url("/slow"))
slow.timeoutInterval = 0.05 // 50 ms
do {
    _ = try await session.data(for: slow)
} catch let error as URLError where error.code == .timedOut {
    print("timed out") // timed out
}

// 2. Retrying with a growing wait: 10 ms, then 20, then 40.
struct HTTPError: Error { let status: Int }

func fetchWithRetry(_ request: URLRequest, attempts maxAttempts: Int) async throws -> String {
    var wait = Duration.milliseconds(10)
    for attempt in 1...maxAttempts {
        do {
            let (data, response) = try await session.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            if status == 503 { throw HTTPError(status: status) } // worth retrying
            return String(decoding: data, as: UTF8.self)
        } catch let error where attempt < maxAttempts && isRetryable(error) {
            print("attempt \(attempt) failed, waiting \(wait)")
            try await Task.sleep(for: wait)
            wait *= 2
        }
    }
    throw URLError(.unknown) // not reached: the last attempt returns or throws
}

func isRetryable(_ error: any Error) -> Bool {
    if let http = error as? HTTPError { return http.status == 503 }
    if let url = error as? URLError { return url.code == .timedOut || url.code == .networkConnectionLost }
    return false
}

print(try await fetchWithRetry(URLRequest(url: server.url("/flaky")), attempts: 5))
// attempt 1 failed, waiting 0.01 seconds
// attempt 2 failed, waiting 0.02 seconds
// ok on attempt 3

// Out of attempts: the last error is thrown to the caller.
attempts.store(0, ordering: .relaxed)
do {
    _ = try await fetchWithRetry(URLRequest(url: server.url("/flaky")), attempts: 2)
} catch let error as HTTPError {
    print("gave up: \(error.status)")
}
// attempt 1 failed, waiting 0.01 seconds
// gave up: 503

// A session-wide limit can also be set on the configuration, with
// timeoutIntervalForRequest (between pieces of data) and
// timeoutIntervalForResource (for the whole transfer).

// TRY IT: add a little random "jitter" to each wait, so that many clients
// do not all retry at the same moment.
