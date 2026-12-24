// 069: Mutex and Atomic
//
// An actor makes callers await. Sometimes you want shared state that
// synchronous code can use too, and that is held for only a moment. The
// Synchronization module has two tools for that. A Mutex guards a value and
// lets one thread at a time into `withLock`. An Atomic holds a simple value,
// such as an Int, that many threads can change at once without a lock.
//
// Run: ./run 69

import Synchronization

// Both types are Sendable, and must be stored with `let`, never `var`: they
// are not copied, only shared. So this class is Sendable with no actor.
final class Stats: Sendable {
    let hits = Atomic<Int>(0)
    let names = Mutex<[String]>([])

    func record(_ name: String) {
        hits.wrappingAdd(1, ordering: .relaxed)    // one indivisible step
        names.withLock { $0.append(name) }          // one task at a time
    }
}

let stats = Stats()

await withTaskGroup(of: Void.self) { group in
    for n in 1...200 {
        group.addTask { stats.record("user\(n % 3)") } // no await: plain calls
    }
}

print(stats.hits.load(ordering: .relaxed)) // 200
let seen = stats.names.withLock { Set($0).sorted() }
print(seen) // ["user0", "user1", "user2"]

// withLock returns whatever its closure returns.
let count = stats.names.withLock { $0.count }
print(count) // 200

// compareExchange changes the value only if it still holds what you expect.
let flag = Atomic<Bool>(false)
let (won, _) = flag.compareExchange(expected: false, desired: true, ordering: .relaxed)
let (wonAgain, _) = flag.compareExchange(expected: false, desired: true, ordering: .relaxed)
print(won, wonAgain) // true false: only the first one switched it

// Keep the closure in withLock short, with no slow or blocking work (it is
// synchronous, so it cannot await anyway): other threads are waiting.

// An Atomic cannot be a var: it must stay in one place in memory.
// var loose = Atomic<Int>(0) // ERROR: variable of type 'Atomic<Int>' must be declared with a 'let'

// TRY IT: add a Mutex<[String: Int]> that counts how many times each name was
// recorded.
