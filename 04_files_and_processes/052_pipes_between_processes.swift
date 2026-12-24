// 052: Connecting programs with pipes
//
// In a shell, `echo ... | sort` sends one program's output into another's
// input. With Process, one Pipe does the same job: the first program writes
// to it, the second reads from it. Your own program can feed a child's input
// too, by writing to a pipe and then closing it to say "that is all".
//
// Run: ./run 52

import Foundation

// printf | sort
let printf = Process()
printf.executableURL = URL(filePath: "/usr/bin/printf")
printf.arguments = ["pear\\napple\\nfig\\n"] // printf turns \n into new lines

let sort = Process()
sort.executableURL = URL(filePath: "/usr/bin/sort")

let between = Pipe()
let result = Pipe()
printf.standardOutput = between
sort.standardInput = between
sort.standardOutput = result

try sort.run()
try printf.run()
let sorted = String(decoding: result.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
printf.waitUntilExit()
sort.waitUntilExit()
print(sorted.split(separator: "\n")) // ["apple", "fig", "pear"]

// Feeding a child from this program: write, then close the writing end.
// Without the close, sort would wait for more input for ever.
let numeric = Process()
numeric.executableURL = URL(filePath: "/usr/bin/sort")
numeric.arguments = ["-n", "-r"] // as numbers, largest first
let input = Pipe()
let output = Pipe()
numeric.standardInput = input
numeric.standardOutput = output
try numeric.run()

let numbers = [5, 100, 42, 7]
input.fileHandleForWriting.write(Data(numbers.map(String.init).joined(separator: "\n").utf8 + [10]))
try input.fileHandleForWriting.close()

let reply = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
numeric.waitUntilExit()
print(reply.split(separator: "\n").compactMap { Int($0) }) // [100, 42, 7, 5]

// TRY IT: add /usr/bin/uniq after sort, and give printf a repeated word.
