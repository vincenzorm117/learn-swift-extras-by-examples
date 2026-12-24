// 043: Directories
//
// FileManager creates, lists, copies, moves and removes files and folders.
// Listing a folder gives its entries in no particular order, so sort them
// when the order matters. An enumerator walks into subfolders as well.
//
// Run: ./run 43

import Foundation

let files = FileManager.default
let root = URL.temporaryDirectory.appending(path: "lesson043")
try? files.removeItem(at: root) // start from nothing, even after a crash
defer { try? files.removeItem(at: root) }

// Make nested folders in one call.
try files.createDirectory(at: root.appending(path: "photos/2026"), withIntermediateDirectories: true)
for name in ["b.txt", "a.txt", "photos/cat.jpg", "photos/2026/beach.jpg"] {
    try Data().write(to: root.appending(path: name))
}

// One level, sorted by name.
let entries = try files.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
print(entries.map(\.lastPathComponent).sorted()) // ["a.txt", "b.txt", "photos"]

// Is it there, and is it a folder?
var isFolder: ObjCBool = false
if files.fileExists(atPath: root.appending(path: "photos").path(), isDirectory: &isFolder) {
    print("photos exists, folder: \(isFolder.boolValue)") // photos exists, folder: true
}

// Every level. Given a path, the enumerator gives paths relative to it. Its
// elements have the type Any, an old Objective-C habit, so match them as
// String.
var all: [String] = []
for case let path as String in files.enumerator(atPath: root.path())! {
    all.append(path)
}
print(all.sorted()) // ["a.txt", "b.txt", "photos", "photos/2026", "photos/2026/beach.jpg", "photos/cat.jpg"]

// Copy, move and remove.
try files.copyItem(at: root.appending(path: "a.txt"), to: root.appending(path: "c.txt"))
try files.moveItem(at: root.appending(path: "b.txt"), to: root.appending(path: "photos/b.txt"))
try files.removeItem(at: root.appending(path: "photos/2026")) // removes what is inside too
print(try files.contentsOfDirectory(atPath: root.path()).sorted()) // ["a.txt", "c.txt", "photos"]
print(try files.contentsOfDirectory(atPath: root.appending(path: "photos").path()).sorted()) // ["b.txt", "cat.jpg"]

// Copying onto a name that is taken is an error.
do {
    try files.copyItem(at: root.appending(path: "a.txt"), to: root.appending(path: "c.txt"))
} catch {
    print("c.txt is already there") // c.txt is already there
}

// TRY IT: list only the .jpg files, at any depth.
