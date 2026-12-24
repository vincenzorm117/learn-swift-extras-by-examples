// Worked answers for quiz 7: Networking
//
// There is often more than one good answer. If the checks pass, yours is fine.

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
    URL(string: base)?.appending(path: path)
}

// 2. Add the query items "q" (the term) and "page" to the URL, in that order.
// (Lesson 087)
func searchURL(_ base: URL, term: String, page: Int) -> URL {
    base.appending(queryItems: [
        URLQueryItem(name: "q", value: term),
        URLQueryItem(name: "page", value: String(page)),
    ])
}

// 3. Build a POST request to the URL with the body, and a Content-Type
// header of "application/json". (Lesson 087)
func jsonPost(to url: URL, body: Data) -> URLRequest {
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = body
    return request
}

// 4. Return a copy of the request with an "Authorization: Bearer TOKEN"
// header. (Lesson 093)
func authorized(_ request: URLRequest, token: String) -> URLRequest {
    var copy = request
    copy.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
    return copy
}

// 5. Return the status code of the response, or nil if it is not an HTTP
// response. (Lesson 089)
func statusCode(of response: URLResponse) -> Int? {
    (response as? HTTPURLResponse)?.statusCode
}

enum StatusKind: Equatable {
    case success, clientError, serverError, other
}

// 6. Sort a status code into its kind: 2xx success, 4xx client error, 5xx
// server error, anything else other. (Lesson 090)
func kind(of status: Int) -> StatusKind {
    switch status {
    case 200..<300: .success
    case 400..<500: .clientError
    case 500..<600: .serverError
    default: .other
    }
}

// 7. Return the data if the response is HTTP with a 2xx status. Otherwise
// throw HTTPError with the status (0 if it is not HTTP at all). (Lesson 090)
func validated(_ data: Data, _ response: URLResponse) throws -> Data {
    let status = (response as? HTTPURLResponse)?.statusCode ?? 0
    guard (200..<300).contains(status) else { throw HTTPError(status: status) }
    return data
}

// 8. Decode a User from JSON whose keys are in snake_case, such as
// {"id": 1, "full_name": "Ada"}. (Lesson 091)
func decodeUser(_ data: Data) throws -> User {
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    return try decoder.decode(User.self, from: data)
}

// 9. Encode the user as JSON with snake_case keys, sorted:
// {"full_name":"Ada","id":1}. (Lesson 092)
func encodeUser(_ user: User) throws -> Data {
    let encoder = JSONEncoder()
    encoder.keyEncodingStrategy = .convertToSnakeCase
    encoder.outputFormatting = [.sortedKeys]
    return try encoder.encode(user)
}

// 10. Return the whole percentage received so far: 250 of 1000 is 25. Return
// 0 when the expected length is unknown (0 or less). (Lesson 094)
func percent(received: Int, expected: Int) -> Int {
    expected > 0 ? received * 100 / expected : 0
}

// 11. Read a streamed line such as "data: 42" and return the number, or nil
// for any other line. (Lesson 095)
func dataValue(_ line: String) -> Int? {
    guard line.hasPrefix("data: ") else { return nil }
    return Int(line.dropFirst(6))
}

// 12. Is the error worth retrying? Yes for URLError .timedOut and
// .networkConnectionLost, and for HTTPError 503. No for anything else.
// (Lesson 096)
func isRetryable(_ error: any Error) -> Bool {
    if let http = error as? HTTPError { return http.status == 503 }
    if let url = error as? URLError {
        return url.code == .timedOut || url.code == .networkConnectionLost
    }
    return false
}

// 13. The waits between retries: start with `first`, and double each time,
// for `count` waits. (Lesson 096)
func backoff(first: Duration, count: Int) -> [Duration] {
    var waits: [Duration] = []
    var wait = first
    for _ in 0..<count {
        waits.append(wait)
        wait *= 2
    }
    return waits
}

// 14. Did the request stop because it was cancelled? True for URLError
// .cancelled and for CancellationError. (Lesson 098)
func wasCancelled(_ error: any Error) -> Bool {
    if error is CancellationError { return true }
    return (error as? URLError)?.code == .cancelled
}

// 15. Add a route to the server: GET /double?n=4 answers with the text "8".
// When n is missing or not a number, answer "need a number" with status 400.
// (Lesson 088)
func addDoubleRoute(to server: TestServer) {
    server.get("/double") { request in
        guard let n = Int(request.query["n"] ?? "") else {
            return .text("need a number", status: 400)
        }
        return .text(String(n * 2))
    }
}

// 16. Fetch the URL with the session and return the body as text, whatever
// the status. (Lesson 089)
func fetchText(_ url: URL, session: URLSession) async throws -> String {
    let (data, _) = try await session.data(from: url)
    return String(decoding: data, as: UTF8.self)
}

// 17. Fetch a User (with snake_case keys) from the URL. Throw HTTPError for a
// status that is not 2xx. You may use validated and decodeUser. (Lesson 091)
func fetchUser(_ url: URL, session: URLSession) async throws -> User {
    let (data, response) = try await session.data(from: url)
    return try decodeUser(validated(data, response))
}

// 18. POST the user, encoded with encodeUser, to the URL as JSON. Return the
// status code the server answers with. (Lesson 092)
func postUser(_ user: User, to url: URL, session: URLSession) async throws -> Int {
    let request = jsonPost(to: url, body: try encodeUser(user))
    let (_, response) = try await session.data(for: request)
    return statusCode(of: response) ?? 0
}

// 19. Send a GET to the URL with an Authorization header for the token, and
// return the status code. (Lesson 093)
func statusWithToken(_ url: URL, token: String, session: URLSession) async throws -> Int {
    let request = authorized(URLRequest(url: url), token: token)
    let (_, response) = try await session.data(for: request)
    return statusCode(of: response) ?? 0
}

// 20. Fetch the URL with a timeout of `seconds`. Return the body as text, or
// "timed out" if the request times out. (Lesson 096)
func fetchOrTimeOut(_ url: URL, seconds: Double, session: URLSession) async -> String {
    var request = URLRequest(url: url)
    request.timeoutInterval = seconds
    do {
        let (data, _) = try await session.data(for: request)
        return String(decoding: data, as: UTF8.self)
    } catch let error as URLError where error.code == .timedOut {
        return "timed out"
    } catch {
        return "other error"
    }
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
        let (data, response) = try await session.data(from: baseURL.appending(path: "users/\(id)"))
        let status = statusCode(of: response) ?? 0
        switch status {
        case 200..<300: return try decodeUser(data)
        case 404: throw Failure.notFound
        default: throw Failure.status(status)
        }
    }
}

// 22. Start fetching the URL in a Task, cancel the task after 10 ms, and
// return true if the fetch ended because it was cancelled. You may use
// wasCancelled. (Lesson 098)
func cancelAfterAMoment(_ url: URL, session: URLSession) async -> Bool {
    let task = Task { try await session.data(from: url) }
    try? await Task.sleep(for: .milliseconds(10))
    task.cancel()
    do {
        _ = try await task.value
        return false
    } catch {
        return wasCancelled(error)
    }
}
