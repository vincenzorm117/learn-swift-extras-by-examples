// The small checker behind the quizzes. You do not need to read this to do a
// quiz, but by the end of the course you will understand all of it.
//
// A quiz is a program. Each `check` at the bottom of a quiz runs in a copy of
// the program of its own, so that a challenge that stops the program, by
// calling todo() or by a crash such as an index out of range, cannot stop the
// others.
//
//     quiz_05_optionals          run every check
//     quiz_05_optionals 3        run only check 3, showing everything it prints
//     quiz_05_optionals --only 3 run check 3 in this process (for a debugger)

import Foundation

/// Stands in for an answer you have not written yet.
public func todo<T>() -> T {
    exit(todoExitCode)
}

/// Stands in for lines of code you have not written yet.
public func todo() -> Never {
    exit(todoExitCode)
}

/// Checks that your answer is the expected value.
@MainActor
public func expect<T: Equatable>(_ actual: T, _ expected: T, line: UInt = #line) {
    if actual != expected {
        report(line, "expected \(String(reflecting: expected))\n     but got \(String(reflecting: actual))")
    }
}

/// Checks a pair of values.
@MainActor
public func expect<A: Equatable, B: Equatable>(_ actual: (A, B), _ expected: (A, B), line: UInt = #line) {
    if actual != expected {
        report(line, "expected \(String(reflecting: expected))\n     but got \(String(reflecting: actual))")
    }
}

/// Checks three values at once.
@MainActor
public func expect<A: Equatable, B: Equatable, C: Equatable>(_ actual: (A, B, C), _ expected: (A, B, C), line: UInt = #line) {
    if actual != expected {
        report(line, "expected \(String(reflecting: expected))\n     but got \(String(reflecting: actual))")
    }
}

/// Checks that a Double is close enough to the expected value.
@MainActor
public func expect(_ actual: Double, _ expected: Double, within tolerance: Double, line: UInt = #line) {
    if !(abs(actual - expected) <= tolerance) {
        report(line, "expected \(expected) (give or take \(tolerance))\n     but got \(actual)")
    }
}

/// Checks that a condition is true.
@MainActor
public func expect(_ condition: Bool, _ message: String = "", line: UInt = #line) {
    if !condition {
        report(line, message.isEmpty ? "expected this to be true" : message)
    }
}

/// One challenge's checks. `number` is the challenge number in the comments.
@MainActor
public func check(_ number: Int, _ name: String, _ body: () -> Void) {
    switch mode {
    case .only(let wanted):
        guard number == wanted else { return }
        body()
        exit(failures == 0 ? 0 : 1)
    case .all, .one:
        if case .one(let wanted) = mode, number != wanted { return }
        runInChild(number, name)
    }
}

/// Prints the score. Call it after the last check.
@MainActor
public func finish() {
    if case .only(let wanted) = mode {
        print("there is no check \(wanted)")
        exit(2)
    }
    if case .one(let wanted) = mode, checked == 0 {
        print("there is no check \(wanted)")
        exit(2)
    }
    print("\n\(solved) of \(checked) solved")
    exit(solved == checked ? 0 : 1)
}

// ---------------------------------------------------------------------------

private let todoExitCode: Int32 = 77

private enum Mode {
    case all
    case one(Int)
    case only(Int)
}

@MainActor private let mode: Mode = {
    let arguments = Array(CommandLine.arguments.dropFirst())
    switch arguments.count {
    case 0:
        return .all
    case 1:
        if let number = Int(arguments[0]) { return .one(number) }
    case 2:
        if arguments[0] == "--only", let number = Int(arguments[1]) { return .only(number) }
    default:
        break
    }
    print("usage: quiz [challenge number]")
    exit(2)
}()

@MainActor private var failures = 0
@MainActor private var solved = 0
@MainActor private var checked = 0

@MainActor
private func report(_ line: UInt, _ message: String) {
    failures += 1
    print("quiz.swift:\(line): \(message)")
}

@MainActor
private func runInChild(_ number: Int, _ name: String) {
    let child = Process()
    child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
    child.arguments = ["--only", String(number)]
    let pipe = Pipe()
    child.standardOutput = pipe
    child.standardError = pipe
    do {
        try child.run()
    } catch {
        print("could not run check \(number): \(error)")
        exit(2)
    }
    let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    child.waitUntilExit()

    let label = "c" + (number < 10 ? "0" : "") + "\(number)_\(name)"
    let passed = child.terminationReason == .exit && child.terminationStatus == 0
    let isTodo = child.terminationReason == .exit && child.terminationStatus == todoExitCode
    checked += 1

    if passed {
        solved += 1
        print("  ok      \(label)")
    } else if isTodo {
        print("  todo    \(label)")
    } else {
        print("  FAILED  \(label)")
    }
    // Show what the check printed when it failed, or always when it is the
    // only check being run, so that your own print() calls are visible.
    let showOutput: Bool
    if case .one = mode { showOutput = true } else { showOutput = !passed && !isTodo }
    if showOutput {
        for line in output.split(separator: "\n", omittingEmptySubsequences: false).dropLast(output.hasSuffix("\n") ? 1 : 0) {
            print("        \(line)")
        }
        if child.terminationReason == .uncaughtSignal {
            print("        (the program crashed)")
        }
    }
}
