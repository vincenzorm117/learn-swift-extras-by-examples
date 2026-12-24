// 176: Using macros
//
// A macro is code that the compiler runs to write more code. A freestanding
// macro starts with # and stands in for an expression or a declaration. An
// attached macro is an attribute, starting with @, on a declaration it adds
// to. You have used both: #fileID, #line and #function fill in where they
// are, and @Observable (lesson 146) writes the tracking code for a class.
// This program shows one warning on purpose, from #warning.
//
// Run: ./run 176

import Observation

// These are replaced, while compiling, by the place where they are written.
print(#fileID)   // _76_using_macros/176_using_macros.swift (module/file)
print(#line)     // 16
print(#function) // _76_using_macros: top-level code is not in a function, so
                 // it gets the module's name (which cannot start with a digit)

func whereAmI(file: String = #fileID, line: Int = #line, function: String = #function) -> String {
    // As default values they take the caller's place, not this function's.
    "\(function) at \(file):\(line)"
}

func caller() -> String { whereAmI() }
print(caller()) // caller() at _76_using_macros/176_using_macros.swift:25

// #warning and #error report a message while compiling. #warning lets the
// build go on; this line shows a warning each time the lesson is built.
#warning("lesson 176: this warning is here on purpose")

// #error stops the build: a way to say "this case is not done yet".
// #error("not finished") // ERROR: not finished

// @Observable is a macro too, made by a compiler plug-in that comes with
// Swift. It rewrites the class you see into one with more code: a registrar
// that records reads and writes, and get and set for each stored property.
@Observable
final class Counter {
    var count = 0
}

let counter = Counter()
withObservationTracking {
    _ = counter.count
} onChange: {
    print("count will change") // count will change
}
counter.count += 1

// To see what a macro wrote, ask the compiler to print each expansion:
//     swiftc -Xfrontend -dump-macro-expansions 176_using_macros.swift
// Editors with Swift support offer "Expand Macro" on a macro, too.

// What a macro gives back is checked like any code. #line becomes a number,
// and a number cannot be called.
// print(#line(5)) // ERROR: cannot call value of non-function type 'Int'

// TRY IT: write a function `log(_ message: String)` that prints the caller's
// line number in front of the message, using a #line default value.
