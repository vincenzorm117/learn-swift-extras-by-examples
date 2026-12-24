// 110: Exit tests: code that stops the program
//
// Some code is meant to stop the process: a failed precondition, fatalError,
// or exit(). A normal test cannot check that, because the test runner would
// stop too. `#expect(processExitsWith:)` runs the closure in a fresh copy of
// the test process and checks how that copy ended. Exit tests are new in
// Swift 6.2, and run on macOS, Linux and Windows.
//
// Run: ./run 110

import Foundation
import Testing

struct Temperature {
    let kelvin: Double

    init(kelvin: Double) {
        precondition(kelvin >= 0, "below absolute zero")
        self.kelvin = kelvin
    }
}

func runTool(_ arguments: [String]) -> Never {
    guard let first = arguments.first else {
        FileHandle.standardError.write(Data("usage: tool <file>\n".utf8))
        exit(64) // the usual code for "used wrongly"
    }
    print("processing \(first)")
    exit(0)
}

@Test func negativeKelvinStops() async {
    // .failure: the process ended in any way except a clean exit.
    await #expect(processExitsWith: .failure) {
        _ = Temperature(kelvin: -1)
    }
}

@Test func validKelvinIsFine() {
    #expect(Temperature(kelvin: 273.15).kelvin == 273.15)
}

@Test func exitCodes() async {
    await #expect(processExitsWith: .exitCode(64)) {
        runTool([])
    }
    await #expect(processExitsWith: .success) {
        runTool(["notes.txt"])
    }
}

// The closure runs in another process, so it cannot simply use variables
// from the test. List them in a capture list with their types; their values
// are copied across.
@Test func usesACapturedValue() async {
    let arguments: [String] = []
    await #expect(processExitsWith: .exitCode(64)) { [arguments = arguments as [String]] in
        runTool(arguments)
    }
}

// Ask for what the process wrote, and the result comes back to check.
@Test func printsUsage() async throws {
    let result = try #require(await #expect(
        processExitsWith: .exitCode(64),
        observing: [\.standardErrorContent]
    ) {
        runTool([])
    })
    let text = String(decoding: result.standardErrorContent, as: UTF8.self)
    #expect(text == "usage: tool <file>\n")
}

// Without a type, the value cannot be copied to the other process.
// @Test func untyped() async { let n: Int32 = 3; await #expect(processExitsWith: .exitCode(3)) { [n] in exit(n) } } // ERROR: Type of captured value 'n' is ambiguous

// TRY IT: add a precondition that Temperature's kelvin is below 1_000_000,
// and an exit test for it.
