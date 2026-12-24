// 139: Splitting and trimming
//
// The standard library's split(separator:) makes an array of every piece at
// once. swift-algorithms adds a lazy split on `.lazy`, which finds pieces only
// as you ask for them: good for long input where you need the first few. It
// also adds trimming(while:), which removes matching elements from both ends,
// and trimmingPrefix and trimmingSuffix for one end.
//
// Run: ./run 139

import Algorithms

let line = "  name,  age ,city,,country  "

// The standard split: empty pieces are dropped unless you ask for them.
print(line.split(separator: ",").count)                                // 4
print(line.split(separator: ",", omittingEmptySubsequences: false).count) // 5

// Trim spaces from both ends of each piece.
let fields = line.split(separator: ",").map { $0.trimming(while: \.isWhitespace) }
print(fields) // ["name", "age", "city", "country"]

// One end only.
let padded = [0, 0, 7, 3, 0, 0]
print(Array(padded.trimmingPrefix(while: { $0 == 0 }))) // [7, 3, 0, 0]
print(Array(padded.trimmingSuffix(while: { $0 == 0 }))) // [0, 0, 7, 3]
print(Array(padded.trimming(while: { $0 == 0 })))       // [7, 3]

// Or in place, on a variable.
var title = "***Sale***"
title.trim(while: { $0 == "*" })
print(title) // Sale

// Lazy split: only the pieces you use are found. Here, the first 3 words of
// a long text; the rest is never looked at.
let text = String(repeating: "lorem ipsum dolor sit amet ", count: 10_000)
let firstWords = text.lazy.split(separator: " ").prefix(3).map { String($0) }
print(Array(firstWords)) // ["lorem", "ipsum", "dolor"]

// By a rule: split at any punctuation.
let sentence = "Wait... what? Yes!"
print(sentence.split(whereSeparator: \.isPunctuation).map { $0.trimming(while: \.isWhitespace) })
// ["Wait", "what", "Yes"]

// TRY IT: read "key = value" lines from a string, trimming spaces around the
// key and the value, and print each pair.
