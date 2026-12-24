// 042: Reading and writing files
//
// A String or Data can be written to a file in one call and read back in one
// call. That is the right tool for files small enough to hold in memory, which
// is most of them. Every file operation can fail, so they all throw. This
// lesson works in a folder of its own in the temporary directory.
//
// Run: ./run 42

import Foundation

let folder = URL.temporaryDirectory.appending(path: "lesson042")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) } // clean up at the end

// Text. `atomically` writes to a temporary file first, then swaps it in, so a
// crash halfway never leaves half a file.
let notes = folder.appending(path: "notes.txt")
try "first line\nsecond line\n".write(to: notes, atomically: true, encoding: .utf8)
let text = try String(contentsOf: notes, encoding: .utf8)
print(text.count, text.hasSuffix("\n")) // 23 true

// Bytes.
let blob = folder.appending(path: "blob.bin")
try Data([0xDE, 0xAD, 0xBE, 0xEF]).write(to: blob)
print(Array(try Data(contentsOf: blob))) // [222, 173, 190, 239]

// Writing again replaces the whole file...
try "replaced\n".write(to: notes, atomically: true, encoding: .utf8)
print(try String(contentsOf: notes, encoding: .utf8), terminator: "") // replaced

// ...unless you ask it not to overwrite.
do {
    try Data("again".utf8).write(to: notes, options: .withoutOverwriting)
} catch let error as CocoaError where error.code == .fileWriteFileExists {
    print("already there") // already there
}

// Reading a file that does not exist throws.
do {
    _ = try String(contentsOf: folder.appending(path: "missing.txt"), encoding: .utf8)
} catch let error as CocoaError {
    print(error.code == .fileReadNoSuchFile) // true
}

// TRY IT: append a line to notes.txt by reading it, adding to the string and
// writing it back.
