// 179: Macro arguments
//
// A macro can take several arguments, with labels and default values, like a
// function. But the macro receives them as syntax, not values: it can read
// the number in `times: 3`, but a variable is only a name to it. So these
// macros insist on literals, and compute their result while compiling. See
// CompileTimeMacros/CompileTimeMacros.swift for how the arguments are read.
//
// Run: ./run 179

import CompileTime

let wave = #fourCharacterCode("WAVE")
print(wave)                        // 1463899717
print(String(wave, radix: 16))     // 57415645: the bytes of W, A, V and E

print(#repeated("ab", times: 3))                 // ababab
print(#repeated("ab", times: 3, separator: "-")) // ab-ab-ab
print(#repeated("na", times: 4, separator: " ") + " Batman") // na na na na Batman

// The arguments are type-checked against the declaration before the macro
// runs, just as for a function.
// print(#repeated("ab", times: "3")) // ERROR: cannot convert value of type 'String' to expected argument type 'Int'

// But a value the macro cannot see is refused by the macro itself.
let count = 3
// print(#repeated("ab", times: count)) // ERROR: times must be an integer literal, 0 or more
print(String(repeating: "ab", count: count)) // ababab (the run-time way)

// And the macro checks what the types cannot.
// let bad = #fourCharacterCode("TOOLONG") // ERROR: "TOOLONG" is not four ASCII characters

// TRY IT: add an `uppercased: Bool = false` parameter to #repeated, read a
// `true` or `false` literal (BooleanLiteralExprSyntax), and use it.
