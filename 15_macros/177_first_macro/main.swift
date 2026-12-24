// 177: A first macro of your own: #stringify
//
// A macro is code that runs in the compiler and writes code for you. This
// lesson is a folder: Stringify/ declares the macro, StringifyMacros/ is a
// compiler plug-in that implements it, and this file uses it. Package.swift
// lists both modules in `folderLessons`. The first build compiles swift-syntax,
// which takes a few minutes; later builds are quick.
//
// Run: ./run 177

import Stringify

let a = 17
let b = 25

// The compiler replaces #stringify(a + b) with (a + b, "a + b").
let (result, code) = #stringify(a + b)
print(result) // 42
print(code)   // a + b

// The argument is kept as it was written, spaces and all.
print(#stringify(a * 2   +   b).1) // a * 2   +   b

// It is type-checked like any other code, after the expansion.
let (text, source) = #stringify("swift".uppercased())
print(text, "came from", source) // SWIFT came from "swift".uppercased()

// The argument must be valid Swift: a macro gets a syntax tree, not loose text.
// print(#stringify(a +)) // ERROR: expected expression after operator

// The macro's signature is checked too: it takes one value.
// print(#stringify()) // ERROR: missing argument for parameter #1 in macro expansion

// TRY IT: in StringifyMacro.swift, make the string say "a + b = " in front of
// the code, and run again. Which part of the output changed?
