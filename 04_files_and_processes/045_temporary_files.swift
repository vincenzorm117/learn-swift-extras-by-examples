// 045: Temporary files
//
// Scratch files belong in the temporary directory, which the system clears
// from time to time. Give each a unique name, such as a UUID, so two runs
// never collide, and remove it yourself with defer. To update an important
// file safely, write the new version next to it and then swap it in.
//
// Run: ./run 45

import Foundation

let files = FileManager.default

// A unique name, removed again when this scope ends.
func withScratchFile(_ body: (URL) throws -> Void) throws {
    let url = URL.temporaryDirectory.appending(path: "scratch-\(UUID().uuidString).txt")
    defer { try? FileManager.default.removeItem(at: url) }
    try body(url)
}

var remembered: URL?
try withScratchFile { url in
    try "working...".write(to: url, atomically: false, encoding: .utf8)
    print(url.lastPathComponent.hasPrefix("scratch-")) // true
    print(files.fileExists(atPath: url.path())) // true
    remembered = url
}
print(files.fileExists(atPath: remembered!.path())) // false: removed by defer

// A whole scratch folder works the same way.
let work = URL.temporaryDirectory.appending(path: "lesson045-\(UUID().uuidString)")
try files.createDirectory(at: work, withIntermediateDirectories: true)
defer { try? files.removeItem(at: work) }

// Safely replacing a file: write the new version to a separate file first,
// then swap. If anything fails before the swap, the old file is untouched.
let settings = work.appending(path: "settings.txt")
try "volume=3\n".write(to: settings, atomically: true, encoding: .utf8)

let draft = work.appending(path: "settings.new")
try "volume=7\n".write(to: draft, atomically: false, encoding: .utf8)
_ = try files.replaceItemAt(settings, withItemAt: draft)

print(try String(contentsOf: settings, encoding: .utf8), terminator: "") // volume=7
print(files.fileExists(atPath: draft.path())) // false: it was moved into place

// TRY IT: make withScratchFile return the value its body returns.
