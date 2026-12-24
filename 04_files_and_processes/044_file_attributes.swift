// 044: File attributes
//
// Besides its contents, a file has attributes: its size, when it was changed,
// who may read or write it. Ask FileManager for all of them, or ask a URL for
// just the values you need. Permissions are the Unix ones, best read in octal:
// 0o644 means the owner may read and write, everyone else may only read.
//
// Run: ./run 44

import Foundation

let files = FileManager.default
let folder = URL.temporaryDirectory.appending(path: "lesson044")
try files.createDirectory(at: folder, withIntermediateDirectories: true)
defer { try? files.removeItem(at: folder) }

let file = folder.appending(path: "data.txt")
try Data(repeating: 65, count: 1500).write(to: file)

// All the attributes, as a dictionary.
let attributes = try files.attributesOfItem(atPath: file.path())
print(attributes[.size] as! Int) // 1500
print(attributes[.type] as! FileAttributeType == .typeRegular) // true
let modified = attributes[.modificationDate] as! Date
print(Date().timeIntervalSince(modified) < 60) // true: it was written just now

// Only the values you ask for, with proper types.
let values = try file.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey, .nameKey])
print(values.name!, values.fileSize!, values.isDirectory!) // data.txt 1500 false

// Changing permissions: only the owner may read and write.
try files.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path())
let permissions = try files.attributesOfItem(atPath: file.path())[.posixPermissions] as! Int
print(String(permissions, radix: 8)) // 600

// Changing the modification date, as `touch` does.
let longAgo = Date(timeIntervalSince1970: 0)
try files.setAttributes([.modificationDate: longAgo], ofItemAtPath: file.path())
print(try files.attributesOfItem(atPath: file.path())[.modificationDate]!) // 1970-01-01 00:00:00 +0000
// (A URL keeps the resource values it has read, so asking the same URL again
// with resourceValues may give the old date.)

// Folders have resource values too.
print(try folder.resourceValues(forKeys: [.isDirectoryKey]).isDirectory!) // true

// TRY IT: add up the sizes of all the files in a folder.
