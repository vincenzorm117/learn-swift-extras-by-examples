// 078: Stream buffering policies
//
// When a stream is fed faster than it is read, the values wait in a buffer.
// By default the buffer has no limit. A buffering policy limits it:
// `.bufferingNewest(n)` keeps the latest n values and drops older ones,
// `.bufferingOldest(n)` keeps the first n and drops new ones. `yield` tells
// you what happened to each value.
//
// Run: ./run 78

// Feeds 1 to 6 into a stream before anything reads it, and returns what
// a reader then gets.
func fill(_ policy: AsyncStream<Int>.Continuation.BufferingPolicy) async -> [Int] {
    let (stream, continuation) = AsyncStream.makeStream(of: Int.self, bufferingPolicy: policy)
    for n in 1...6 {
        continuation.yield(n)
    }
    continuation.finish()

    var received: [Int] = []
    for await n in stream { received.append(n) }
    return received
}

print(await fill(.unbounded))          // [1, 2, 3, 4, 5, 6]
print(await fill(.bufferingNewest(2))) // [5, 6]: only the latest survive
print(await fill(.bufferingOldest(2))) // [1, 2]: later values were refused

// Latest-wins suits things like a sensor reading or a progress value, where
// only the current value matters. Oldest-wins suits work you must not
// reorder but can afford to turn away.

// yield returns a YieldResult, so the producer can see each outcome. (The
// stream must be kept: once nothing holds it, it is terminated.)
let (letters, continuation) = AsyncStream.makeStream(of: String.self, bufferingPolicy: .bufferingOldest(1))
print(continuation.yield("a")) // enqueued(remaining: 0): room for 0 more
print(continuation.yield("b")) // dropped("b"): the buffer was full
continuation.finish()
print(continuation.yield("c")) // terminated: the stream has ended
for await letter in letters {
    print("read \(letter)") // read a
}

// With .bufferingNewest, the value dropped is the oldest one waiting.
let (latest, newest) = AsyncStream.makeStream(of: String.self, bufferingPolicy: .bufferingNewest(1))
print(newest.yield("x")) // enqueued(remaining: 0)
print(newest.yield("y")) // dropped("x")
newest.finish()
for await value in latest {
    print("read \(value)") // read y
}

// TRY IT: what does fill(.bufferingNewest(0)) return? Guess, then check.
