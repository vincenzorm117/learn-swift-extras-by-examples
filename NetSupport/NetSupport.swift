// NetSupport: a tiny HTTP/1.1 server for the networking lessons (section 7).
//
// The lessons need a server to talk to, but must work offline. This one runs
// inside the lesson's own program, on 127.0.0.1 (this computer only), at a
// free port the system picks. You give it routes: a method, a path, and a
// function that turns a Request into a Response.
//
//     let server = TestServer()
//     server.get("/hello") { request in
//         .text("Hello, \(request.query["name"] ?? "world")!")
//     }
//     try await server.start()
//     defer { server.stop() }
//     let url = server.url("/hello?name=Ada") // http://127.0.0.1:PORT/hello?name=Ada
//
// It is built on Network.framework: an NWListener accepts connections, and
// each connection is read, answered and closed. It handles one request per
// connection, and only what the lessons need, so it is not a real web server.

import Foundation
import Network
import Synchronization

// MARK: - Requests and responses

/// A request, as the server received it.
public struct Request: Sendable {
    /// "GET", "POST" and so on, in capitals.
    public let method: String
    /// The path without the query, such as "/users/1".
    public let path: String
    /// The query items, such as ["page": "2"] for "?page=2".
    public let query: [String: String]
    /// The headers, with names in lower case: "content-type", "authorization".
    public let headers: [String: String]
    /// The body, empty for most GET requests.
    public let body: Data

    /// A header by name, in any case.
    public func header(_ name: String) -> String? {
        headers[name.lowercased()]
    }

    /// The body as UTF-8 text.
    public var text: String {
        String(decoding: body, as: UTF8.self)
    }

    /// Decodes the body as JSON.
    public func decode<T: Decodable>(_ type: T.Type) throws -> T {
        try JSONDecoder().decode(type, from: body)
    }
}

/// A response for the server to send back.
public struct Response: Sendable {
    /// What to send as the body.
    public enum Body: Sendable {
        /// The whole body at once, with a Content-Length header.
        case data(Data)
        /// The body in pieces, with a pause before each piece, using chunked
        /// transfer encoding. The client sees the pieces arrive over time.
        case chunks([Data], every: Duration)
    }

    public var status: Int
    public var headers: [String: String]
    public var body: Body
    /// How long to wait before answering at all, to imitate a slow server.
    public var delay: Duration = .zero

    public init(status: Int = 200, headers: [String: String] = [:], body: Data = Data()) {
        self.status = status
        self.headers = headers
        self.body = .data(body)
    }

    /// A plain-text response.
    public static func text(_ text: String, status: Int = 200) -> Response {
        Response(status: status, headers: ["Content-Type": "text/plain; charset=utf-8"], body: Data(text.utf8))
    }

    /// A JSON response, encoded with sorted keys so that the output is
    /// always the same.
    public static func json<T: Encodable>(_ value: T, status: Int = 200) -> Response {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let body = (try? encoder.encode(value)) ?? Data()
        return Response(status: status, headers: ["Content-Type": "application/json"], body: body)
    }

    /// An empty response with just a status code.
    public static func status(_ status: Int) -> Response {
        Response(status: status)
    }

    /// A streamed text response: each piece is sent after a pause.
    public static func stream(_ pieces: [String], every interval: Duration) -> Response {
        // "nosniff" tells URLSession not to hold back the first few hundred
        // bytes of text while it guesses the content type, so each piece
        // reaches the client as soon as it is sent.
        var response = Response(headers: [
            "Content-Type": "text/plain; charset=utf-8",
            "X-Content-Type-Options": "nosniff",
        ])
        response.body = .chunks(pieces.map { Data($0.utf8) }, every: interval)
        return response
    }

    /// The same response, sent after a pause.
    public func delayed(by delay: Duration) -> Response {
        var copy = self
        copy.delay = delay
        return copy
    }

    /// The same response with one more header.
    public func header(_ name: String, _ value: String) -> Response {
        var copy = self
        copy.headers[name] = value
        return copy
    }
}

/// A route's code: it gets the request and returns the response.
public typealias Handler = @Sendable (Request) async -> Response

// MARK: - The server

/// A small HTTP server on 127.0.0.1, for lessons and tests.
public final class TestServer: Sendable {
    private struct Route {
        let method: String
        let path: String
        let handler: Handler
    }

    private struct State {
        var routes: [Route] = []
        var listener: NWListener?
        var port: UInt16 = 0
    }

    private let state = Mutex(State())
    private let queue = DispatchQueue(label: "NetSupport.TestServer")

    public init() {}

    // Adding routes

    /// Answers requests with this method and path.
    public func route(_ method: String, _ path: String, _ handler: @escaping Handler) {
        state.withLock { $0.routes.append(Route(method: method.uppercased(), path: path, handler: handler)) }
    }

    public func get(_ path: String, _ handler: @escaping Handler) { route("GET", path, handler) }
    public func post(_ path: String, _ handler: @escaping Handler) { route("POST", path, handler) }
    public func put(_ path: String, _ handler: @escaping Handler) { route("PUT", path, handler) }
    public func delete(_ path: String, _ handler: @escaping Handler) { route("DELETE", path, handler) }

    // Starting and stopping

    /// Starts listening on 127.0.0.1 at a free port, and returns once the
    /// server is ready for requests.
    public func start() async throws {
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: "127.0.0.1", port: .any)
        let listener = try NWListener(using: parameters)

        listener.newConnectionHandler = { [self] connection in
            connection.start(queue: queue)
            Task { await serve(connection) }
        }

        // Wait for the listener to say that it is ready, or that it failed.
        let resumed = Mutex(false)
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            listener.stateUpdateHandler = { newState in
                let first = resumed.withLock { done in
                    defer { done = true }
                    return !done
                }
                switch newState {
                case .ready where first:
                    continuation.resume()
                case .failed(let error) where first:
                    continuation.resume(throwing: error)
                default:
                    break
                }
            }
            listener.start(queue: queue)
        }
        state.withLock {
            $0.listener = listener
            $0.port = listener.port?.rawValue ?? 0
        }
    }

    /// Stops listening.
    public func stop() {
        state.withLock {
            $0.listener?.cancel()
            $0.listener = nil
        }
    }

    /// The port the server listens on, once started.
    public var port: UInt16 {
        state.withLock { $0.port }
    }

    /// The server's address, such as http://127.0.0.1:52011
    public var baseURL: URL {
        URL(string: "http://127.0.0.1:\(port)")!
    }

    /// The full URL for a path, which may include a query: url("/a?b=1").
    public func url(_ pathAndQuery: String) -> URL {
        URL(string: "http://127.0.0.1:\(port)\(pathAndQuery)")!
    }

    // MARK: - Serving one connection

    private func serve(_ connection: NWConnection) async {
        defer { connection.cancel() }
        guard let request = try? await readRequest(from: connection) else { return }

        let handler = state.withLock { state in
            state.routes.first { $0.method == request.method && $0.path == request.path }?.handler
        }
        let response = await handler?(request) ?? .text("no route for \(request.method) \(request.path)", status: 404)

        if response.delay > .zero {
            try? await Task.sleep(for: response.delay)
        }
        try? await write(response, to: connection)
    }

    /// Reads bytes until the headers, and then the whole body, have arrived.
    private func readRequest(from connection: NWConnection) async throws -> Request? {
        var buffer = Data()
        let separator = Data("\r\n\r\n".utf8)

        // First the request line and headers, which end with a blank line.
        while buffer.range(of: separator) == nil {
            guard let more = try await receive(from: connection) else { return nil }
            buffer.append(more)
        }
        let headerEnd = buffer.range(of: separator)!
        let head = String(decoding: buffer[..<headerEnd.lowerBound], as: UTF8.self)
        var body = Data(buffer[headerEnd.upperBound...])

        var lines = head.components(separatedBy: "\r\n")
        let requestLine = lines.removeFirst().split(separator: " ")
        guard requestLine.count >= 2 else { return nil }

        var headers: [String: String] = [:]
        for line in lines {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let name = line[..<colon].lowercased()
            let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            headers[name] = value
        }

        // Then the body: Content-Length says how many bytes to expect.
        let length = Int(headers["content-length"] ?? "") ?? 0
        while body.count < length {
            guard let more = try await receive(from: connection) else { break }
            body.append(more)
        }

        let target = URLComponents(string: String(requestLine[1]))
        var query: [String: String] = [:]
        for item in target?.queryItems ?? [] {
            query[item.name] = item.value ?? ""
        }
        return Request(
            method: String(requestLine[0]).uppercased(),
            path: target?.path ?? "/",
            query: query,
            headers: headers,
            body: body.prefix(length)
        )
    }

    private func write(_ response: Response, to connection: NWConnection) async throws {
        var head = "HTTP/1.1 \(response.status) \(Self.reason(for: response.status))\r\n"
        var headers = response.headers
        headers["Connection"] = "close"
        switch response.body {
        case .data(let data):
            headers["Content-Length"] = String(data.count)
        case .chunks:
            headers["Transfer-Encoding"] = "chunked"
        }
        for (name, value) in headers.sorted(by: { $0.key < $1.key }) {
            head += "\(name): \(value)\r\n"
        }
        head += "\r\n"

        switch response.body {
        case .data(let data):
            try await send(Data(head.utf8) + data, on: connection)
        case .chunks(let pieces, let interval):
            try await send(Data(head.utf8), on: connection)
            for piece in pieces {
                try await Task.sleep(for: interval)
                // Each chunk: its size in hexadecimal, then the bytes.
                let chunk = Data("\(String(piece.count, radix: 16))\r\n".utf8) + piece + Data("\r\n".utf8)
                try await send(chunk, on: connection)
            }
            try await send(Data("0\r\n\r\n".utf8), on: connection) // the end
        }
    }

    // MARK: - Network.framework calls, made async with continuations

    /// The next bytes from the connection, or nil once it has closed.
    private func receive(from connection: NWConnection) async throws -> Data? {
        try await withCheckedThrowingContinuation { continuation in
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { data, _, isComplete, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let data, !data.isEmpty {
                    continuation.resume(returning: data)
                } else {
                    continuation.resume(returning: isComplete ? nil : Data())
                }
            }
        }
    }

    private func send(_ data: Data, on connection: NWConnection) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, any Error>) in
            connection.send(content: data, completion: .contentProcessed { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            })
        }
    }

    private static func reason(for status: Int) -> String {
        switch status {
        case 200: "OK"
        case 201: "Created"
        case 204: "No Content"
        case 301: "Moved Permanently"
        case 304: "Not Modified"
        case 400: "Bad Request"
        case 401: "Unauthorized"
        case 403: "Forbidden"
        case 404: "Not Found"
        case 429: "Too Many Requests"
        case 500: "Internal Server Error"
        case 503: "Service Unavailable"
        default: "Status \(status)"
        }
    }
}
