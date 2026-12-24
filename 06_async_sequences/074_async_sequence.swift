// 074: AsyncSequence and for await
//
// An AsyncSequence is like a Sequence whose next value may take time to
// arrive: lines from a file, messages from a server, ticks of a timer. You
// loop over one with `for await`, which waits for each value in turn and ends
// when the sequence ends. If the sequence can fail, write `for try await`.
//
// Run: ./run 74

import AsyncAlgorithms

// The swift-async-algorithms package adds `.async`, which turns any ordinary
// sequence into an async one. Handy for trying things out.
let numbers = [3, 1, 4, 1, 5].async

for await n in numbers {
    print(n, terminator: " ") // 3 1 4 1 5
}
print()

// `break` and `continue` work as in any loop. Breaking out stops asking for
// values, so the rest are never produced.
for await n in (1...1_000_000).async {
    if n.isMultiple(of: 2) { continue }
    if n > 7 { break }
    print(n, terminator: " ") // 1 3 5 7
}
print()

// You have met one async sequence already: a task group (lesson 058) hands
// out its results with for await.
let squares = await withTaskGroup(of: Int.self) { group in
    for n in 1...3 { group.addTask { n * n } }
    var all: [Int] = []
    for await square in group { all.append(square) }
    return all.sorted()
}
print(squares) // [1, 4, 9]

// A plain for-in cannot wait, so it cannot loop over an async sequence.
// for n in numbers { print(n) } // ERROR: for-in loop requires 'AsyncSyncSequence<[Int]>' to conform to 'Sequence'

// TRY IT: loop over "hello".async and print each character in upper case.
