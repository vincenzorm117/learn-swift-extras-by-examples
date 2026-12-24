// 181: Member macros: adding members to a type
//
// A member macro is attached to a type and adds declarations inside it:
// properties, methods, initializers, nested types. It can read the whole type
// first. @CaseChecks reads an enum's cases and adds an `isX` property for
// each, plus a list of the case names. See CaseChecksMacros/CaseChecksMacro.swift.
//
// Run: ./run 181

import CaseChecks

@CaseChecks
enum Download {
    case waiting
    case running(percent: Int)
    case finished(path: String), failed
}

// The macro added, inside the enum:
//     var isWaiting: Bool { if case .waiting = self { return true }; return false }
//     var isRunning: Bool { ... }
//     var isFinished: Bool { ... }
//     var isFailed: Bool { ... }
//     static var caseNames: [String] { ["waiting", "running", "finished", "failed"] }

let downloads: [Download] = [.waiting, .running(percent: 40), .finished(path: "/tmp/a"), .failed]

print(downloads.filter(\.isRunning).count) // 1
print(downloads.map(\.isFinished))         // [false, false, true, false]
print(Download.caseNames)                  // ["waiting", "running", "finished", "failed"]

// A case added later gets its property at the next build, with nothing else
// to update. The members are real code, checked like code you wrote.
// print(Download.waiting.isPaused) // ERROR: value of type 'Download' has no member 'isPaused'

// The macro refuses other kinds of type.
// @CaseChecks struct Point { var x = 0 } // ERROR: @CaseChecks only works on an enum

// TRY IT: add a case `paused` to Download and print `Download.paused.isPaused`.
