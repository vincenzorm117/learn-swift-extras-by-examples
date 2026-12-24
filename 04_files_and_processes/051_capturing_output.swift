// 051: Capturing a program's output
//
// To use what another program prints, connect its standard output to a Pipe
// and read from the pipe. Read everything before waiting for the program to
// end: a pipe holds only a little, so a program with a lot to say would wait
// for you to read while you wait for it to finish, and neither would move.
//
// Run: ./run 51

import Foundation

// Runs a program and returns its exit status and everything it printed.
func run(_ path: String, _ arguments: [String]) throws -> (status: Int32, output: String) {
    let process = Process()
    process.executableURL = URL(filePath: path)
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = pipe // both streams into one pipe, so one read gets all
    try process.run()
    let data = pipe.fileHandleForReading.readDataToEndOfFile() // until the program closes it
    process.waitUntilExit()
    return (process.terminationStatus, String(decoding: data, as: UTF8.self))
}

let echo = try run("/bin/echo", ["one", "two"])
print(echo.status, echo.output.debugDescription) // 0 "one two\n"

// Output becomes data to work with.
let folder = URL.temporaryDirectory.appending(path: "lesson051")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }
for name in ["c.txt", "a.txt", "b.md"] {
    try Data().write(to: folder.appending(path: name))
}
let listing = try run("/bin/ls", [folder.path(percentEncoded: false)])
let names = listing.output.split(separator: "\n")
print(names) // ["a.txt", "b.md", "c.txt"]
print(names.filter { $0.hasSuffix(".txt") }.count) // 2

// Errors come through the same pipe here, with a status that is not 0.
let failed = try run("/bin/ls", [folder.appending(path: "missing").path(percentEncoded: false)])
print(failed.status) // 1
print(failed.output.contains("No such file or directory")) // true

// To keep the two streams apart, give each its own Pipe. With small output
// reading one and then the other is fine; with large output on both, read
// them at the same time, for example with `async let` (lesson 056).
let separate = Process()
separate.executableURL = URL(filePath: "/bin/ls")
separate.arguments = [folder.path(percentEncoded: false), "/no/such/place"]
let out = Pipe()
let err = Pipe()
separate.standardOutput = out
separate.standardError = err
try separate.run()
let outText = String(decoding: out.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
let errText = String(decoding: err.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
separate.waitUntilExit()
print(outText.contains("a.txt"), errText.contains("/no/such/place")) // true true

// TRY IT: use run() to call /usr/bin/wc -l on a file you wrote, and turn its
// output into an Int.
