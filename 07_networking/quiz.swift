// Quiz 7: Networking (lessons 087-098)
//
// Replace each todo() with your own code, then run: ./quiz 7
// Check just one challenge, such as number 3: ./quiz 7 3
// Worked answers: quiz_answers.swift, next to this file
//
// Nothing here needs the internet. The first challenges build requests and
// read responses without sending anything; the later ones talk to a local
// TestServer, through the `runBlocking` helper below.

import QuizSupport // todo(), check() and expect()
import Foundation
import NetSupport
import Synchronization

// Runs async work off the main actor and blocks until it has finished, so
// that a synchronous check can use the result. There is nothing to change.
func runBlocking<T: Sendable>(_ work: @escaping @Sendable () async -> T) -> T {
    let result = Mutex<T?>(nil)
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        let value = await work()
        result.withLock { $0 = value }
        done.signal()
    }
    done.wait()
    return result.withLock { $0! }
}

// Used by the checks: makes a TestServer, lets `configure` add routes, and
// starts it. There is nothing to change.
func startServer(_ configure: (TestServer) -> Void) -> TestServer {
    let server = TestServer()
    configure(server)
    runBlocking { try? await server.start() }
    return server
}

struct User: Codable, Equatable, Sendable {
    let id: Int
    let fullName: String
}

struct HTTPError: Error, Equatable {
    let status: Int
}

// 1. Make a URL from the base text and add the path to it with
// appending(path:). Return nil if the base is not a valid URL. (Lesson 087)
func makeURL(base: String, path: String) -> URL? {
    todo()
}

// 2. Add the query items "q" (the term) and "page" to the URL, in that order.
// (Lesson 087)
func searchURL(_ base: URL, term: String, page: Int) -> URL {
    todo()
}

// 3. Build a POST request to the URL with the body, and a Content-Type
// header of "application/json". (Lesson 087)
func jsonPost(to url: URL, body: Data) -> URLRequest {
    todo()
}

// 4. Return a copy of the request with an "Authorization: Bearer TOKEN"
// header. (Lesson 093)
func authorized(_ request: URLRequest, token: String) -> URLRequest {
    todo()
}

// 5. Return the status code of the response, or nil if it is not an HTTP
// response. (Lesson 089)
func statusCode(of response: URLResponse) -> Int? {
    todo()
}

enum StatusKind: Equatable {
    case success, clientError, serverError, other
}

// 6. Sort a status code into its kind: 2xx success, 4xx client error, 5xx
// server error, anything else other. (Lesson 090)
func kind(of status: Int) -> StatusKind {
    todo()
}

// 7. Return the data if the response is HTTP with a 2xx status. Otherwise
// throw HTTPError with the status (0 if it is not HTTP at all). (Lesson 090)
func validated(_ data: Data, _ response: URLResponse) throws -> Data {
    todo()
}

// 8. Decode a User from JSON whose keys are in snake_case, such as
// {"id": 1, "full_name": "Ada"}. (Lesson 091)
func decodeUser(_ data: Data) throws -> User {
    todo()
}

// 9. Encode the user as JSON with snake_case keys, sorted:
// {"full_name":"Ada","id":1}. (Lesson 092)
func encodeUser(_ user: User) throws -> Data {
    todo()
}

// 10. Return the whole percentage received so far: 250 of 1000 is 25. Return
// 0 when the expected length is unknown (0 or less). (Lesson 094)
func percent(received: Int, expected: Int) -> Int {
    todo()
}

// 11. Read a streamed line such as "data: 42" and return the number, or nil
// for any other line. (Lesson 095)
func dataValue(_ line: String) -> Int? {
    todo()
}

// 12. Is the error worth retrying? Yes for URLError .timedOut and
// .networkConnectionLost, and for HTTPError 503. No for anything else.
// (Lesson 096)
func isRetryable(_ error: any Error) -> Bool {
    todo()
}

// 13. The waits between retries: start with `first`, and double each time,
// for `count` waits. (Lesson 096)
func backoff(first: Duration, count: Int) -> [Duration] {
    todo()
}

// 14. Did the request stop because it was cancelled? True for URLError
// .cancelled and for CancellationError. (Lesson 098)
func wasCancelled(_ error: any Error) -> Bool {
    todo()
}

// 15. Add a route to the server: GET /double?n=4 answers with the text "8".
// When n is missing or not a number, answer "need a number" with status 400.
// (Lesson 088)
func addDoubleRoute(to server: TestServer) {
    todo()
}

// 16. Fetch the URL with the session and return the body as text, whatever
// the status. (Lesson 089)
func fetchText(_ url: URL, session: URLSession) async throws -> String {
    todo()
}

// 17. Fetch a User (with snake_case keys) from the URL. Throw HTTPError for a
// status that is not 2xx. You may use validated and decodeUser. (Lesson 091)
func fetchUser(_ url: URL, session: URLSession) async throws -> User {
    todo()
}

// 18. POST the user, encoded with encodeUser, to the URL as JSON. Return the
// status code the server answers with. (Lesson 092)
func postUser(_ user: User, to url: URL, session: URLSession) async throws -> Int {
    todo()
}

// 19. Send a GET to the URL with an Authorization header for the token, and
// return the status code. (Lesson 093)
func statusWithToken(_ url: URL, token: String, session: URLSession) async throws -> Int {
    todo()
}

// 20. Fetch the URL with a timeout of `seconds`. Return the body as text, or
// "timed out" if the request times out. (Lesson 096)
func fetchOrTimeOut(_ url: URL, seconds: Double, session: URLSession) async -> String {
    todo()
}

// 21. Finish this client. user(id:) gets "users/ID" under the base URL and
// decodes it (snake_case keys). A 404 throws Failure.notFound, and any other
// status that is not 2xx throws Failure.status with the code. (Lesson 097)
struct UsersClient: Sendable {
    enum Failure: Error, Equatable {
        case notFound
        case status(Int)
    }

    let baseURL: URL
    let session: URLSession

    func user(id: Int) async throws -> User {
        todo()
    }
}

// 22. Start fetching the URL in a Task, cancel the task after 10 ms, and
// return true if the fetch ended because it was cancelled. You may use
// wasCancelled. (Lesson 098)
func cancelAfterAMoment(_ url: URL, session: URLSession) async -> Bool {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "makeURL") {
    expect(makeURL(base: "https://example.com", path: "a/b")?.absoluteString, "https://example.com/a/b")
    expect(makeURL(base: "", path: "a"), nil)
}

check(2, "searchURL") {
    let url = searchURL(URL(string: "https://example.com/search")!, term: "swift code", page: 2)
    expect(url.absoluteString, "https://example.com/search?q=swift%20code&page=2")
}

check(3, "jsonPost") {
    let request = jsonPost(to: URL(string: "https://example.com/u")!, body: Data("{}".utf8))
    expect(request.httpMethod, "POST")
    expect(request.value(forHTTPHeaderField: "Content-Type"), "application/json")
    expect(request.httpBody, Data("{}".utf8))
}

check(4, "authorized") {
    let request = authorized(URLRequest(url: URL(string: "https://example.com")!), token: "abc")
    expect(request.value(forHTTPHeaderField: "Authorization"), "Bearer abc")
}

check(5, "statusCode") {
    let url = URL(string: "https://example.com")!
    let http = HTTPURLResponse(url: url, statusCode: 201, httpVersion: nil, headerFields: nil)!
    expect(statusCode(of: http), 201)
    let plain = URLResponse(url: url, mimeType: nil, expectedContentLength: 0, textEncodingName: nil)
    expect(statusCode(of: plain), nil)
}

check(6, "kind") {
    expect(kind(of: 204), .success)
    expect(kind(of: 404), .clientError)
    expect(kind(of: 503), .serverError)
    expect(kind(of: 302), .other)
}

check(7, "validated") {
    let url = URL(string: "https://example.com")!
    let ok = HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)!
    let missing = HTTPURLResponse(url: url, statusCode: 404, httpVersion: nil, headerFields: nil)!
    expect(try? validated(Data("hi".utf8), ok), Data("hi".utf8))
    do {
        _ = try validated(Data(), missing)
        expect(false, "expected an HTTPError")
    } catch {
        expect(error as? HTTPError, HTTPError(status: 404))
    }
}

check(8, "decodeUser") {
    let data = Data(#"{"id": 7, "full_name": "Grace Hopper"}"#.utf8)
    expect(try? decodeUser(data), User(id: 7, fullName: "Grace Hopper"))
}

check(9, "encodeUser") {
    let data = try? encodeUser(User(id: 1, fullName: "Ada"))
    expect(data.map { String(decoding: $0, as: UTF8.self) }, #"{"full_name":"Ada","id":1}"#)
}

check(10, "percent") {
    expect(percent(received: 250, expected: 1000), 25)
    expect(percent(received: 1000, expected: 1000), 100)
    expect(percent(received: 5, expected: -1), 0)
}

check(11, "dataValue") {
    expect(dataValue("data: 42"), 42)
    expect(dataValue("event: end"), nil)
    expect(dataValue("data: x"), nil)
}

check(12, "isRetryable") {
    expect(isRetryable(URLError(.timedOut)), true)
    expect(isRetryable(URLError(.networkConnectionLost)), true)
    expect(isRetryable(URLError(.badURL)), false)
    expect(isRetryable(HTTPError(status: 503)), true)
    expect(isRetryable(HTTPError(status: 404)), false)
}

check(13, "backoff") {
    expect(backoff(first: .milliseconds(10), count: 4), [.milliseconds(10), .milliseconds(20), .milliseconds(40), .milliseconds(80)])
    expect(backoff(first: .seconds(1), count: 0), [])
}

check(14, "wasCancelled") {
    expect(wasCancelled(URLError(.cancelled)), true)
    expect(wasCancelled(CancellationError()), true)
    expect(wasCancelled(URLError(.timedOut)), false)
}

check(15, "addDoubleRoute") {
    let server = startServer { addDoubleRoute(to: $0) }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    let results = runBlocking { () async -> [String] in
        var all: [String] = []
        for path in ["/double?n=4", "/double?n=x"] {
            let (data, response) = (try? await session.data(from: server.url(path))) ?? (Data(), URLResponse())
            all.append("\((response as? HTTPURLResponse)?.statusCode ?? 0) \(String(decoding: data, as: UTF8.self))")
        }
        return all
    }
    expect(results, ["200 8", "400 need a number"])
}

check(16, "fetchText") {
    let server = startServer { $0.get("/hi") { _ in .text("hello there") } }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    expect(runBlocking { try? await fetchText(server.url("/hi"), session: session) }, "hello there")
}

check(17, "fetchUser") {
    let server = startServer {
        $0.get("/users/1") { _ in .text(#"{"id": 1, "full_name": "Ada Lovelace"}"#) }
    }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    expect(runBlocking { try? await fetchUser(server.url("/users/1"), session: session) }, User(id: 1, fullName: "Ada Lovelace"))
    let failure = runBlocking { () async -> HTTPError? in
        do {
            _ = try await fetchUser(server.url("/users/2"), session: session)
            return nil
        } catch {
            return error as? HTTPError
        }
    }
    expect(failure, HTTPError(status: 404))
}

check(18, "postUser") {
    let server = startServer {
        $0.post("/users") { request in
            guard request.header("content-type") == "application/json",
                  request.text == #"{"full_name":"Alan Turing","id":5}"# else {
                return .status(400)
            }
            return .status(201)
        }
    }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    let status = runBlocking { try? await postUser(User(id: 5, fullName: "Alan Turing"), to: server.url("/users"), session: session) }
    expect(status, 201)
}

check(19, "statusWithToken") {
    let server = startServer {
        $0.get("/secret") { request in
            .status(request.header("Authorization") == "Bearer opensesame" ? 200 : 401)
        }
    }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    expect(runBlocking { try? await statusWithToken(server.url("/secret"), token: "opensesame", session: session) }, 200)
    expect(runBlocking { try? await statusWithToken(server.url("/secret"), token: "guess", session: session) }, 401)
}

check(20, "fetchOrTimeOut") {
    let server = startServer {
        $0.get("/quick") { _ in .text("quick") }
        $0.get("/slow") { _ in Response.text("slow").delayed(by: .milliseconds(500)) }
    }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    expect(runBlocking { await fetchOrTimeOut(server.url("/quick"), seconds: 5, session: session) }, "quick")
    expect(runBlocking { await fetchOrTimeOut(server.url("/slow"), seconds: 0.05, session: session) }, "timed out")
}

check(21, "UsersClient") {
    let server = startServer {
        $0.get("/users/3") { _ in .text(#"{"id": 3, "full_name": "Katherine Johnson"}"#) }
        $0.get("/users/4") { _ in .status(500) }
    }
    defer { server.stop() }
    let client = UsersClient(baseURL: server.baseURL, session: URLSession(configuration: .ephemeral))
    expect(runBlocking { try? await client.user(id: 3) }, User(id: 3, fullName: "Katherine Johnson"))
    let failures = runBlocking { () async -> [UsersClient.Failure?] in
        var all: [UsersClient.Failure?] = []
        for id in [9, 4] {
            do {
                _ = try await client.user(id: id)
                all.append(nil)
            } catch {
                all.append(error as? UsersClient.Failure)
            }
        }
        return all
    }
    expect(failures, [.notFound, .status(500)])
}

check(22, "cancelAfterAMoment") {
    let server = startServer {
        $0.get("/slow") { _ in Response.text("slow").delayed(by: .milliseconds(500)) }
    }
    defer { server.stop() }
    let session = URLSession(configuration: .ephemeral)
    expect(runBlocking { await cancelAfterAMoment(server.url("/slow"), session: session) }, true)
}

finish()
