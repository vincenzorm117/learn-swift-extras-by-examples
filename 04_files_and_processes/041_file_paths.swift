// 041: File paths with URL
//
// Foundation uses URL for file paths as well as web addresses. Build paths by
// appending components rather than gluing strings, so the slashes are always
// right, and take them apart with properties such as lastPathComponent. None
// of this touches the disk: a URL is only a name for a place.
//
// Run: ./run 41

import Foundation

let report = URL(filePath: "/Users/ada/Documents/report.txt")
print(report.path()) // /Users/ada/Documents/report.txt
print(report.lastPathComponent) // report.txt
print(report.pathExtension) // txt
print(report.deletingPathExtension().lastPathComponent) // report
print(report.deletingLastPathComponent().path()) // /Users/ada/Documents/
print(report.isFileURL) // true

// Building a path a piece at a time.
let documents = URL(filePath: "/Users/ada/Documents", directoryHint: .isDirectory)
let photo = documents.appending(path: "Trips/2026/beach.jpg")
print(photo.path()) // /Users/ada/Documents/Trips/2026/beach.jpg
print(photo.pathComponents) // ["/", "Users", "ada", "Documents", "Trips", "2026", "beach.jpg"]

print(photo.deletingPathExtension().appendingPathExtension("png").lastPathComponent) // beach.png

// ".." and "." are only tidied up when you ask.
let messy = URL(filePath: "/Users/ada/Documents/../Downloads/./file.zip")
print(messy.standardized.path()) // /Users/ada/Downloads/file.zip

// Places that differ from computer to computer.
print(URL.temporaryDirectory.path()) // such as /var/folders/xy/abc123/T/
print(URL.homeDirectory.lastPathComponent) // your user name

// A plain path string, for APIs that want one. A URL is not a String, so ask
// for it.
print(report.path(percentEncoded: false)) // /Users/ada/Documents/report.txt
// let text: String = report // ERROR: cannot convert value of type 'URL' to specified type 'String'

// TRY IT: build the URL for "notes/todo.md" inside your home folder.
