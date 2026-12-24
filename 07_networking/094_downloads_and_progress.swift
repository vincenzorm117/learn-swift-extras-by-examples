// 094: Downloads and progress
//
// `download(for:)` saves the body straight to a temporary file instead of
// keeping it in memory, which suits big files. The file is deleted when the
// call returns... unless you move it first. To show progress, `bytes(for:)`
// gives the body as an async sequence of bytes as they arrive; compare the
// count with the response's expectedContentLength.
//
// Run: ./run 94

import Foundation
import NetSupport

// A 100,000-byte "file" on the server.
let payload = Data(repeating: UInt8(ascii: "x"), count: 100_000)

let server = TestServer()
server.get("/file.bin") { _ in
    Response(headers: ["Content-Type": "application/octet-stream"], body: payload)
}
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

// Our own folder in the temporary directory, removed at the end.
let folder = FileManager.default.temporaryDirectory.appending(path: "lesson094-\(UUID().uuidString)")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

// 1. download(for:): the body goes to a temporary file.
let request = URLRequest(url: server.url("/file.bin"))
let (temporaryFile, response) = try await session.download(for: request)
print((response as? HTTPURLResponse)?.statusCode ?? 0) // 200

let saved = folder.appending(path: "file.bin")
try FileManager.default.moveItem(at: temporaryFile, to: saved) // keep it
let size = try FileManager.default.attributesOfItem(atPath: saved.path)[.size] as? Int
print(size ?? 0) // 100000

// 2. bytes(for:): count bytes as they come in, and report each quarter.
let (bytes, bytesResponse) = try await session.bytes(for: request)
let expected = Int(bytesResponse.expectedContentLength) // -1 if unknown
print("expecting \(expected) bytes") // expecting 100000 bytes

var received = 0
var nextReport = 25
var copy = Data()
copy.reserveCapacity(expected)
for try await byte in bytes {
    copy.append(byte)
    received += 1
    let percent = received * 100 / expected
    if percent >= nextReport {
        print("\(nextReport)%") // 25%, 50%, 75%, 100%
        nextReport += 25
    }
}
print(copy == payload) // true

// Reading byte by byte is fine for a lesson, but slow for large files: for
// those, use download(for:), or a download task with a delegate that is told
// about progress.

// TRY IT: show progress in tenths instead of quarters.
