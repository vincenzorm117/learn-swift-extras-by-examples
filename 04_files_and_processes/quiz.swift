// Quiz 4: Files and processes (lessons 041-053)
//
// Replace each todo() with your own code, then run: ./quiz 4
// Check just one challenge, such as number 3: ./quiz 4 3
// Worked answers: quiz_answers.swift, next to this file
//
// The checks work only in folders of their own inside the temporary
// directory, and remove them afterwards.

import Foundation
import QuizSupport // todo(), check() and expect()

// 1. Return the file name at the end of the path, such as "report.txt".
// (Lesson 041)
func fileName(_ path: String) -> String {
    todo()
}

// 2. Return the path with its extension changed, such as "/a/photo.jpg" to
// "/a/photo.png". (Lesson 041)
func changingExtension(of path: String, to newExtension: String) -> String {
    todo()
}

// 3. Add the parts to the end of the folder path, one folder or file each,
// and return the resulting path. (Lesson 041)
func joined(_ folder: String, _ parts: [String]) -> String {
    todo()
}

// 4. Write the text to the file as UTF-8, then read it back and return what
// was read. Return nil if anything fails. (Lesson 042)
func saveAndLoad(_ text: String, at url: URL) -> String? {
    todo()
}

// 5. Add the line and a "\n" to the end of the file, creating the file if it
// does not exist yet. (Lessons 042 and 047)
func appendLine(_ line: String, to url: URL) throws {
    todo()
}

// 6. Return the names of the entries directly inside the folder, sorted.
// Return an empty array if the folder cannot be read. (Lesson 043)
func entries(in folder: URL) -> [String] {
    todo()
}

// 7. Return the paths of all the files (not folders) inside the folder, at any
// depth, relative to it and sorted, such as ["a.txt", "sub/b.txt"].
// (Lesson 043)
func allFiles(under folder: URL) -> [String] {
    todo()
}

// 8. Return the size of the file in bytes, or nil if it does not exist.
// (Lesson 044)
func size(of url: URL) -> Int? {
    todo()
}

// 9. Change the file's permissions so that only its owner may read and write
// it (0o600). (Lesson 044)
func makePrivate(_ url: URL) throws {
    todo()
}

// 10. Return a new URL in the temporary directory with a unique name and the
// given extension. Do not create the file. (Lesson 045)
func scratchURL(extension ext: String) -> URL {
    todo()
}

// 11. Return the number of lines in the file that are not empty. Return 0 if
// it cannot be read. (Lesson 046)
func nonEmptyLineCount(_ url: URL) -> Int {
    todo()
}

// 12. Return the longest line in the file, or nil if it has no lines or
// cannot be read. If two lines are equally long, return the first. (Lesson
// 046)
func longestLine(in url: URL) -> String? {
    todo()
}

// 13. Read `count` bytes starting at byte `offset` of the file, with a
// FileHandle. Return nil if the file cannot be opened. (Lesson 047)
func bytes(of url: URL, at offset: UInt64, count: Int) -> Data? {
    todo()
}

// 14. Find an option's value in a list of arguments, written either as
// "--name value" or "--name=value". Return nil if it is not there or has no
// value. (Lesson 048)
func optionValue(_ name: String, in arguments: [String]) -> String? {
    todo()
}

// 15. Return the value of the environment variable, or the fallback if it is
// not set. (Lesson 049)
func environment(_ name: String, or fallback: String) -> String {
    todo()
}

// 16. Run the program with the arguments and return what it printed to
// standard output. Return nil if it cannot be started. (Lessons 050 and 051)
func output(of path: String, _ arguments: [String]) -> String? {
    todo()
}

// 17. Sort the lines by sending them, one per line, to the standard input of
// /usr/bin/sort, and reading its output. (Lesson 052)
func sortedBySortCommand(_ lines: [String]) -> [String] {
    todo()
}

// 18. Run the program, hiding anything it prints, and return its exit
// status. Return -1 if it cannot be started. (Lesson 053)
func exitStatus(of path: String, _ arguments: [String]) -> Int32 {
    todo()
}

// 19. Start /bin/sleep with the argument "30", stop it with terminate(), and
// return the signal number that ended it. (Lesson 053)
func stopSleeper() -> Int32 {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "fileName") {
    expect(fileName("/Users/ada/Documents/report.txt"), "report.txt")
    expect(fileName("notes.md"), "notes.md")
}

check(2, "changingExtension") {
    expect(changingExtension(of: "/a/photo.jpg", to: "png"), "/a/photo.png")
    expect(changingExtension(of: "/a/archive.tar.gz", to: "zip"), "/a/archive.tar.zip")
}

check(3, "joined") {
    expect(joined("/Users/ada", ["Documents", "Trips", "beach.jpg"]), "/Users/ada/Documents/Trips/beach.jpg")
    expect(joined("/tmp", []), "/tmp/")
}

check(4, "saveAndLoad") {
    let folder = scratchFolder()
    expect(saveAndLoad("héllo\n", at: folder.appending(path: "a.txt")), "héllo\n")
    expect(saveAndLoad("x", at: folder.appending(path: "no/such/folder/a.txt")), nil)
}

check(5, "appendLine") {
    let folder = scratchFolder()
    let file = folder.appending(path: "log.txt")
    try? appendLine("one", to: file)
    try? appendLine("two", to: file)
    expect(try? String(contentsOf: file, encoding: .utf8), "one\ntwo\n")
}

check(6, "entries") {
    let folder = scratchFolder()
    try? FileManager.default.createDirectory(at: folder.appending(path: "sub"), withIntermediateDirectories: true)
    try? Data().write(to: folder.appending(path: "b.txt"))
    try? Data().write(to: folder.appending(path: "a.txt"))
    try? Data().write(to: folder.appending(path: "sub/c.txt"))
    expect(entries(in: folder), ["a.txt", "b.txt", "sub"])
    expect(entries(in: folder.appending(path: "missing")), [])
}

check(7, "allFiles") {
    let folder = scratchFolder()
    try? FileManager.default.createDirectory(at: folder.appending(path: "sub/deeper"), withIntermediateDirectories: true)
    for name in ["z.txt", "sub/b.txt", "sub/deeper/a.txt"] {
        try? Data().write(to: folder.appending(path: name))
    }
    expect(allFiles(under: folder), ["sub/b.txt", "sub/deeper/a.txt", "z.txt"])
}

check(8, "size") {
    let folder = scratchFolder()
    try? Data(count: 1234).write(to: folder.appending(path: "a.bin"))
    expect(size(of: folder.appending(path: "a.bin")), 1234)
    expect(size(of: folder.appending(path: "missing.bin")), nil)
}

check(9, "makePrivate") {
    let folder = scratchFolder()
    let file = folder.appending(path: "secret.txt")
    try? Data().write(to: file)
    try? makePrivate(file)
    let permissions = (try? FileManager.default.attributesOfItem(atPath: file.path()))?[.posixPermissions] as? Int
    expect(permissions, 0o600)
}

check(10, "scratchURL") {
    let a = scratchURL(extension: "txt")
    let b = scratchURL(extension: "txt")
    expect(a != b, "two calls should give different URLs")
    expect(a.pathExtension, "txt")
    expect(a.deletingLastPathComponent().standardizedFileURL == URL.temporaryDirectory.standardizedFileURL, "it should be in the temporary directory")
    expect(!FileManager.default.fileExists(atPath: a.path()), "the file should not be created")
}

check(11, "nonEmptyLineCount") {
    let file = scratchFolder().appending(path: "test.txt")
    try? "one\n\ntwo\nthree\n".write(to: file, atomically: true, encoding: .utf8)
    expect(nonEmptyLineCount(file), 3)
    expect(nonEmptyLineCount(scratchFolder().appending(path: "missing.txt")), 0)
}

check(12, "longestLine") {
    let file = scratchFolder().appending(path: "test.txt")
    try? "ab\nabcd\nwxyz\na\n".write(to: file, atomically: true, encoding: .utf8)
    expect(longestLine(in: file), "abcd")
    try? "".write(to: file, atomically: true, encoding: .utf8)
    expect(longestLine(in: file), nil)
}

check(13, "bytes") {
    let file = scratchFolder().appending(path: "test.txt")
    try? "hello world".write(to: file, atomically: true, encoding: .utf8)
    expect(bytes(of: file, at: 6, count: 5), Data("world".utf8))
    expect(bytes(of: file, at: 9, count: 10), Data("ld".utf8))
    expect(bytes(of: scratchFolder().appending(path: "missing.txt"), at: 0, count: 1), nil)
}

check(14, "optionValue") {
    expect(optionValue("name", in: ["--loud", "--name", "ada"]), "ada")
    expect(optionValue("name", in: ["--name=bo", "x"]), "bo")
    expect(optionValue("name", in: ["--name"]), nil)
    expect(optionValue("name", in: ["--names", "x"]), nil)
}

check(15, "environment") {
    expect(environment("PATH", or: "none") != "none", "PATH should be set")
    expect(environment("QUIZ_04_SURELY_NOT_SET", or: "fallback"), "fallback")
}

check(16, "output") {
    expect(output(of: "/bin/echo", ["hi", "there"]), "hi there\n")
    expect(output(of: "/bin/no-such-program", []), nil)
}

check(17, "sortedBySortCommand") {
    expect(sortedBySortCommand(["pear", "apple", "fig"]), ["apple", "fig", "pear"])
}

check(18, "exitStatus") {
    expect(exitStatus(of: "/usr/bin/true", []), 0)
    expect(exitStatus(of: "/usr/bin/false", []), 1)
    expect(exitStatus(of: "/bin/ls", ["/no/such/place"]), 1)
    expect(exitStatus(of: "/bin/no-such-program", []), -1)
}

check(19, "stopSleeper") {
    expect(stopSleeper(), 15)
}

// Each check runs as a process of its own, and gets a folder of its own in
// the temporary directory. atexit removes it when the process ends, even when
// the check stops early at a todo().
func scratchFolder() -> URL {
    let folder = URL.temporaryDirectory.appending(path: "quiz04-\(ProcessInfo.processInfo.processIdentifier)")
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    atexit {
        let folder = URL.temporaryDirectory.appending(path: "quiz04-\(ProcessInfo.processInfo.processIdentifier)")
        try? FileManager.default.removeItem(at: folder)
    }
    return folder
}

finish()
