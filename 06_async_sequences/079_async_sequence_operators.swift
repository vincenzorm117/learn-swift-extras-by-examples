// 079: Operators on async sequences
//
// Async sequences have most of the operators you know from arrays: map,
// filter, compactMap, prefix, dropFirst, first(where:), reduce and more. They
// are lazy: each one wraps the sequence and does its work only as values are
// pulled through, one at a time. Their closures may even await.
//
// Run: ./run 79

import AsyncAlgorithms

let readings = [12, -1, 15, 18, 400, 21, 19].async // -1 and 400 are faulty

// Each step wraps the last; nothing runs until the loop pulls values.
let cleaned = readings
    .filter { $0 >= 0 && $0 < 100 } // drop faulty readings
    .map { "\($0) C" }

for await reading in cleaned {
    print(reading, terminator: " ") // 12 C 15 C 18 C 21 C 19 C
}
print()

// prefix and dropFirst take or skip a number of values. prefix(while:)
// stops at the first value that fails the test.
for await n in readings.dropFirst(2).prefix(3) {
    print(n, terminator: " ") // 15 18 400
}
print()
for await n in readings.prefix(while: { $0 < 100 }) {
    print(n, terminator: " ") // 12 -1 15 18
}
print()

// compactMap drops nils, as with arrays.
let words = ["1", "two", "3"].async
for await n in words.compactMap({ Int($0) }) {
    print(n, terminator: " ") // 1 3
}
print()

// Operators that return one value need await.
print(await readings.first { $0 > 16 } ?? 0)          // 18
print(await readings.contains(400))                   // true
print(await readings.reduce(0) { max($0, $1) })       // 400
print(await readings.allSatisfy { $0 > -10 })         // true

// The closure of map may await, for example to look something up.
func label(for n: Int) async -> String {
    try? await Task.sleep(for: .milliseconds(1))
    return n.isMultiple(of: 2) ? "even" : "odd"
}
for await text in [1, 2].async.map({ await label(for: $0) }) {
    print(text) // odd, then even
}

// The package adds more, such as removeDuplicates and a collecting
// initializer for arrays.
let steady = [1, 1, 2, 2, 2, 3, 1].async.removeDuplicates()
print(await Array(steady)) // [1, 2, 3, 1]

// TRY IT: from `readings`, print the sum of the good readings only.
