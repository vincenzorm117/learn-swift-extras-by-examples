// 048: Command-line arguments
//
// CommandLine.arguments holds the words typed after the program's name. The
// first element is the program itself. For anything beyond a couple of
// options, the swift-argument-parser package (lesson 111) is better; this is
// what it is built on. Try: ./run 48 --loud hello world
//
// Run: ./run 48

import Foundation

let all = CommandLine.arguments
print(URL(filePath: all[0]).lastPathComponent) // 048_command_line_arguments
let words = Array(all.dropFirst())
print(words) // [] with no arguments; ["--loud", "hello", "world"] with the ones above

// Walk through the words: options start with "--", and --times takes the
// word after it as its value. Everything else is the message.
var loud = false
var times = 1
var rest: [String] = []
var index = 0
while index < words.count {
    let word = words[index]
    if word == "--loud" {
        loud = true
    } else if word == "--times", index + 1 < words.count, let n = Int(words[index + 1]) {
        times = n
        index += 1 // the value is used up too
    } else {
        rest.append(word)
    }
    index += 1
}

let message = rest.isEmpty ? "nothing to say" : rest.joined(separator: " ")
for _ in 0..<times {
    print(loud ? message.uppercased() : message) // nothing to say (with no arguments)
}

// TRY IT: run ./run 48 --times 2 hi. Then make "--times" without a number
// print an error to standard error.
