// 046: Reading a file line by line
//
// A small file can be read whole and split into lines. A large one, such as a
// log of many gigabytes, should be read a line at a time, so that only one
// line is in memory at once. `url.lines` does that; it is an async sequence,
// so it is used with `for try await` (lesson 074 says more).
//
// Run: ./run 46

import Foundation

let folder = URL.temporaryDirectory.appending(path: "lesson046")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

let log = folder.appending(path: "server.log")
try """
INFO started
WARN disk 80% full

ERROR disk full
INFO stopped
""".write(to: log, atomically: true, encoding: .utf8)

// Small files: read it all, then split.
let text = try String(contentsOf: log, encoding: .utf8)
let lines = text.split(separator: "\n")
print(lines.count) // 4: split drops the empty line
print(text.split(separator: "\n", omittingEmptySubsequences: false).count) // 5

// Every kind of line ending, "\n", "\r\n" and more.
print("a\r\nb\nc".components(separatedBy: .newlines)) // ["a", "", "b", "c"]
var seen: [String] = []
"a\r\nb\nc".enumerateLines { line, _ in seen.append(line) }
print(seen) // ["a", "b", "c"]: this one treats "\r\n" as a single ending

// Large files: one line at a time. Empty lines are skipped.
var errors = 0
for try await line in log.lines {
    if line.hasPrefix("ERROR") {
        errors += 1
        print("found:", line) // found: ERROR disk full
    }
}
print(errors) // 1

// TRY IT: count the lines of each level (INFO, WARN, ERROR) in a dictionary.
