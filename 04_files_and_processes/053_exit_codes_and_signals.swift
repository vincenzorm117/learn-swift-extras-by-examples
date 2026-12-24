// 053: Exit codes and signals
//
// A program ends in one of two ways. It can exit with a status: 0 means
// success, anything else a kind of failure. Or it can be stopped by a signal,
// such as SIGTERM, a polite request to quit. terminationReason says which, and
// terminationStatus gives the number. Your own program sets its status with
// exit(_:).
//
// Run: ./run 53

import Foundation

func runAndWait(_ path: String, _ arguments: [String] = []) throws -> Process {
    let process = Process()
    process.executableURL = URL(filePath: path)
    process.arguments = arguments
    process.standardError = FileHandle.nullDevice // hide its error messages
    try process.run()
    process.waitUntilExit()
    return process
}

let ok = try runAndWait("/usr/bin/true")
print(ok.terminationReason == .exit, ok.terminationStatus) // true 0

let fails = try runAndWait("/usr/bin/false")
print(fails.terminationStatus) // 1

// Many programs use different numbers for different problems.
let missing = try runAndWait("/bin/ls", ["/no/such/place"])
print(missing.terminationStatus) // 1

// Stopping a program with a signal. terminate() sends SIGTERM.
let sleeper = Process()
sleeper.executableURL = URL(filePath: "/bin/sleep")
sleeper.arguments = ["30"]
try sleeper.run()
sleeper.terminate()
sleeper.waitUntilExit()
print(sleeper.terminationReason == .uncaughtSignal) // true
print(sleeper.terminationStatus, sleeper.terminationStatus == SIGTERM) // 15 true

// A handler can be told when a program ends, instead of waiting for it.
// It runs on another thread, and waitUntilExit() does not wait for the
// handler, so wait for the handler itself before this program exits.
let done = Process()
let handled = DispatchSemaphore(value: 0)
done.executableURL = URL(filePath: "/usr/bin/true")
done.terminationHandler = { process in
    print("finished with", process.terminationStatus) // finished with 0
    handled.signal()
}
try done.run()
handled.wait()

// This program's own status. A shell can test it: ./run 53 && echo worked
let problems = 0
exit(problems == 0 ? EXIT_SUCCESS : EXIT_FAILURE)

// TRY IT: change `problems` to 1, run `./run 53; echo $?` and see the status.
