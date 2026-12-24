// 084: Chunks and timers
//
// AsyncTimerSequence gives a value at a regular interval, like a clock that
// ticks. Grouping values into chunks is the other half of this lesson:
// `chunks(ofCount:)` makes groups of a set size, `chunked(by:)` with a test
// starts a new group when the test fails, and `chunked(by: timer)` collects
// whatever arrived during each tick, which is how logs and metrics get
// batched.
//
// Run: ./run 84

import AsyncAlgorithms

// A timer that ticks every 10 ms. It never ends by itself, so take a few.
var ticks = 0
for await _ in AsyncTimerSequence(interval: .milliseconds(10), clock: .continuous).prefix(3) {
    ticks += 1
}
print("ticked \(ticks) times") // ticked 3 times

// Groups of three; the last group may be short.
for await group in (1...8).async.chunks(ofCount: 3) {
    print(group) // [1, 2, 3], [4, 5, 6], [7, 8]
}

// A new group whenever the test between neighbours fails: here, runs of
// rising numbers.
for await run in [1, 2, 5, 3, 4, 1].async.chunked(by: { $0 < $1 }) {
    print(run) // [1, 2, 5], [3, 4], [1]
}

// Batching by time: a value every 2 ms, collected into groups every 25 ms.
// `.repeating(every:)` is a shorter way to write the timer.
let (events, feed) = AsyncStream.makeStream(of: Int.self)
let source = Task {
    for n in 1...30 {
        feed.yield(n)
        try? await Task.sleep(for: .milliseconds(2))
    }
    feed.finish()
}

var batches: [[Int]] = []
for await batch in events.chunked(by: .repeating(every: .milliseconds(25))) {
    batches.append(batch)
}
await source.value

// How many values land in each batch depends on timing, but none are lost
// and they stay in order.
print(batches.count > 1)                           // true
print(batches.flatMap { $0 } == Array(1...30))     // true

// TRY IT: use chunks(ofCount: 4, or: .repeating(every: .milliseconds(25)))
// to cap each batch at four values.
