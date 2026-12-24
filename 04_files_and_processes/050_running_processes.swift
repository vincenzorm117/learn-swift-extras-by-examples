// 050: Running another program
//
// Process starts another program and can wait for it to finish. Give it the
// full path of the executable and its arguments as a list: there is no shell,
// so no word splitting and no "*" expansion. The child writes straight to the
// same terminal as this program.
//
// Run: ./run 50

import Foundation

let echo = Process()
echo.executableURL = URL(filePath: "/bin/echo")
echo.arguments = ["hello", "from", "echo"]

// print keeps text in a buffer for a while; empty it first, so that the
// lines come out in the order they were written.
print("starting echo")
fflush(nil)
try echo.run() // starts the program and returns at once
echo.waitUntilExit()
print("echo finished with status", echo.terminationStatus)
// starting echo
// hello from echo
// echo finished with status 0

// An argument with spaces stays one argument: there is no shell to split it.
let folder = URL.temporaryDirectory.appending(path: "lesson050")
try FileManager.default.createDirectory(at: folder.appending(path: "my files"), withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: folder) }

let ls = Process()
ls.executableURL = URL(filePath: "/bin/ls")
ls.arguments = [folder.path(percentEncoded: false)]
fflush(nil)
try ls.run()
ls.waitUntilExit() // my files

// A program that is not there: run() throws.
let missing = Process()
missing.executableURL = URL(filePath: "/bin/no-such-program")
do {
    try missing.run()
} catch {
    print("could not start it") // could not start it
}

// TRY IT: run /bin/date with the argument "-u".
