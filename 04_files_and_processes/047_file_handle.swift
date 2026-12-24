// 047: FileHandle
//
// FileHandle gives finer control than reading or writing whole files: append
// to the end, read a chunk from the middle, or write to standard output and
// standard error. Remember to close a handle when you are done with it; defer
// makes that hard to forget.
//
// Run: ./run 47

import Foundation

// Standard output and standard error are file handles too. Bytes written
// this way are not held in a buffer the way print's text can be.
FileHandle.standardOutput.write(Data("to standard output\n".utf8)) // to standard output
FileHandle.standardError.write(Data("to standard error\n".utf8)) // to standard error: shown in the terminal, not sent to a pipe or file

let folder = URL.temporaryDirectory.appending(path: "lesson047")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

let file = folder.appending(path: "journal.txt")
try "day 1\n".write(to: file, atomically: true, encoding: .utf8)

// Appending: open for writing, jump to the end, write.
do {
    let writer = try FileHandle(forWritingTo: file)
    defer { try? writer.close() }
    try writer.seekToEnd()
    try writer.write(contentsOf: Data("day 2\nday 3\n".utf8))
}
print(try String(contentsOf: file, encoding: .utf8).split(separator: "\n")) // ["day 1", "day 2", "day 3"]

// Reading part of a file: jump to a position, read a number of bytes.
do {
    let reader = try FileHandle(forReadingFrom: file)
    defer { try? reader.close() }
    try reader.seek(toOffset: 6)
    let chunk = try reader.read(upToCount: 5)!
    print(String(decoding: chunk, as: UTF8.self)) // day 2
    print(try reader.offset()) // 11
    let rest = try reader.readToEnd()!
    print(rest.count) // 7: "\nday 3\n"
}

// Opening a file that does not exist throws.
print((try? FileHandle(forReadingFrom: folder.appending(path: "nope"))) == nil) // true

// TRY IT: read the file in chunks of 4 bytes and print how many chunks there
// were.
