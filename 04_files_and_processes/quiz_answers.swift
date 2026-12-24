// Worked answers for quiz 4: Files and processes
//
// There is often more than one good answer. If the checks pass, yours is fine.

// 1. Return the file name at the end of the path, such as "report.txt".
// (Lesson 041)
func fileName(_ path: String) -> String {
    URL(filePath: path).lastPathComponent
}

// 2. Return the path with its extension changed, such as "/a/photo.jpg" to
// "/a/photo.png". (Lesson 041)
func changingExtension(of path: String, to newExtension: String) -> String {
    URL(filePath: path).deletingPathExtension().appendingPathExtension(newExtension).path()
}

// 3. Add the parts to the end of the folder path, one folder or file each,
// and return the resulting path. (Lesson 041)
func joined(_ folder: String, _ parts: [String]) -> String {
    var url = URL(filePath: folder, directoryHint: .isDirectory)
    for part in parts {
        url = url.appending(path: part)
    }
    return url.path()
}

// 4. Write the text to the file as UTF-8, then read it back and return what
// was read. Return nil if anything fails. (Lesson 042)
func saveAndLoad(_ text: String, at url: URL) -> String? {
    do {
        try text.write(to: url, atomically: true, encoding: .utf8)
        return try String(contentsOf: url, encoding: .utf8)
    } catch {
        return nil
    }
}

// 5. Add the line and a "\n" to the end of the file, creating the file if it
// does not exist yet. (Lessons 042 and 047)
func appendLine(_ line: String, to url: URL) throws {
    let data = Data((line + "\n").utf8)
    if !FileManager.default.fileExists(atPath: url.path()) {
        try data.write(to: url)
        return
    }
    let handle = try FileHandle(forWritingTo: url)
    defer { try? handle.close() }
    try handle.seekToEnd()
    try handle.write(contentsOf: data)
}

// 6. Return the names of the entries directly inside the folder, sorted.
// Return an empty array if the folder cannot be read. (Lesson 043)
func entries(in folder: URL) -> [String] {
    let names = try? FileManager.default.contentsOfDirectory(atPath: folder.path())
    return (names ?? []).sorted()
}

// 7. Return the paths of all the files (not folders) inside the folder, at any
// depth, relative to it and sorted, such as ["a.txt", "sub/b.txt"].
// (Lesson 043)
func allFiles(under folder: URL) -> [String] {
    let files = FileManager.default
    var result: [String] = []
    guard let walker = files.enumerator(atPath: folder.path()) else { return [] }
    for case let path as String in walker {
        var isFolder: ObjCBool = false
        if files.fileExists(atPath: folder.appending(path: path).path(), isDirectory: &isFolder), !isFolder.boolValue {
            result.append(path)
        }
    }
    return result.sorted()
}

// 8. Return the size of the file in bytes, or nil if it does not exist.
// (Lesson 044)
func size(of url: URL) -> Int? {
    try? FileManager.default.attributesOfItem(atPath: url.path())[.size] as? Int
}

// 9. Change the file's permissions so that only its owner may read and write
// it (0o600). (Lesson 044)
func makePrivate(_ url: URL) throws {
    try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path())
}

// 10. Return a new URL in the temporary directory with a unique name and the
// given extension. Do not create the file. (Lesson 045)
func scratchURL(extension ext: String) -> URL {
    URL.temporaryDirectory.appending(path: UUID().uuidString).appendingPathExtension(ext)
}

// 11. Return the number of lines in the file that are not empty. Return 0 if
// it cannot be read. (Lesson 046)
func nonEmptyLineCount(_ url: URL) -> Int {
    guard let text = try? String(contentsOf: url, encoding: .utf8) else { return 0 }
    return text.split(separator: "\n").count
}

// 12. Return the longest line in the file, or nil if it has no lines or
// cannot be read. If two lines are equally long, return the first. (Lesson
// 046)
func longestLine(in url: URL) -> String? {
    guard let text = try? String(contentsOf: url, encoding: .utf8) else { return nil }
    var best: Substring?
    for line in text.split(separator: "\n") where line.count > (best?.count ?? -1) {
        best = line
    }
    return best.map(String.init)
}

// 13. Read `count` bytes starting at byte `offset` of the file, with a
// FileHandle. Return nil if the file cannot be opened. (Lesson 047)
func bytes(of url: URL, at offset: UInt64, count: Int) -> Data? {
    guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
    defer { try? handle.close() }
    do {
        try handle.seek(toOffset: offset)
        return try handle.read(upToCount: count) ?? Data()
    } catch {
        return nil
    }
}

// 14. Find an option's value in a list of arguments, written either as
// "--name value" or "--name=value". Return nil if it is not there or has no
// value. (Lesson 048)
func optionValue(_ name: String, in arguments: [String]) -> String? {
    for (index, argument) in arguments.enumerated() {
        if argument == "--\(name)" {
            return index + 1 < arguments.count ? arguments[index + 1] : nil
        }
        if argument.hasPrefix("--\(name)=") {
            return String(argument.dropFirst(name.count + 3))
        }
    }
    return nil
}

// 15. Return the value of the environment variable, or the fallback if it is
// not set. (Lesson 049)
func environment(_ name: String, or fallback: String) -> String {
    ProcessInfo.processInfo.environment[name] ?? fallback
}

// 16. Run the program with the arguments and return what it printed to
// standard output. Return nil if it cannot be started. (Lessons 050 and 051)
func output(of path: String, _ arguments: [String]) -> String? {
    let process = Process()
    process.executableURL = URL(filePath: path)
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    do {
        try process.run()
    } catch {
        return nil
    }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return String(decoding: data, as: UTF8.self)
}

// 17. Sort the lines by sending them, one per line, to the standard input of
// /usr/bin/sort, and reading its output. (Lesson 052)
func sortedBySortCommand(_ lines: [String]) -> [String] {
    let sort = Process()
    sort.executableURL = URL(filePath: "/usr/bin/sort")
    let input = Pipe()
    let output = Pipe()
    sort.standardInput = input
    sort.standardOutput = output
    guard (try? sort.run()) != nil else { return [] }
    input.fileHandleForWriting.write(Data(lines.map { $0 + "\n" }.joined().utf8))
    try? input.fileHandleForWriting.close()
    let data = output.fileHandleForReading.readDataToEndOfFile()
    sort.waitUntilExit()
    return String(decoding: data, as: UTF8.self).split(separator: "\n").map(String.init)
}

// 18. Run the program, hiding anything it prints, and return its exit
// status. Return -1 if it cannot be started. (Lesson 053)
func exitStatus(of path: String, _ arguments: [String]) -> Int32 {
    let process = Process()
    process.executableURL = URL(filePath: path)
    process.arguments = arguments
    process.standardOutput = FileHandle.nullDevice
    process.standardError = FileHandle.nullDevice
    do {
        try process.run()
    } catch {
        return -1
    }
    process.waitUntilExit()
    return process.terminationStatus
}

// 19. Start /bin/sleep with the argument "30", stop it with terminate(), and
// return the signal number that ended it. (Lesson 053)
func stopSleeper() -> Int32 {
    let sleeper = Process()
    sleeper.executableURL = URL(filePath: "/bin/sleep")
    sleeper.arguments = ["30"]
    guard (try? sleeper.run()) != nil else { return -1 }
    sleeper.terminate()
    sleeper.waitUntilExit()
    return sleeper.terminationReason == .uncaughtSignal ? sleeper.terminationStatus : -1
}
