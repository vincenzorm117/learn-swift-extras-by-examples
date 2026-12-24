// 085: Async bytes and lines
//
// Foundation can read a file as an async sequence, so a large file is
// handled a piece at a time rather than loaded whole. `url.lines` gives its
// lines, `url.resourceBytes` its bytes, and a FileHandle has `bytes`, whose
// `.lines` does the same for an open file. The same calls work for web URLs,
// which section 7 uses.
//
// Run: ./run 85

import Foundation

// Work in a folder of our own inside the temporary directory.
let folder = FileManager.default.temporaryDirectory
    .appending(path: "lesson085-\(UUID().uuidString)")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) } // clean up at the end

let file = folder.appending(path: "visits.log")
let text = """
    GET /home 200
    GET /about 200
    POST /login 401
    GET /missing 404
    POST /login 200
    """
try text.write(to: file, atomically: true, encoding: .utf8)

// Lines, one at a time, without the line breaks.
var failures = 0
for try await line in file.lines {
    if let status = line.split(separator: " ").last, status != "200" {
        failures += 1
        print("problem: \(line)") // problem: POST /login 401, then GET /missing 404
    }
}
print("\(failures) failures") // 2 failures

// Bytes, one UInt8 at a time. Counting them gives the file size.
var byteCount = 0
var newlines = 0
for try await byte in file.resourceBytes {
    byteCount += 1
    if byte == UInt8(ascii: "\n") { newlines += 1 }
}
print(byteCount, newlines) // 77 4

// The operators from lesson 079 work here as well.
let handle = try FileHandle(forReadingFrom: file)
let posts = try await handle.bytes.lines.filter { $0.hasPrefix("POST") }.reduce(0) { n, _ in n + 1 }
try handle.close()
print("\(posts) posts") // 2 posts

// TRY IT: print each path (the middle word) in upper case, using
// `file.lines.map`.
