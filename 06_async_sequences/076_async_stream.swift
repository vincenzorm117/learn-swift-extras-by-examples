// 076: AsyncStream
//
// Writing an iterator by hand is work. AsyncStream is a ready-made async
// sequence that you feed from outside: its closure gets a continuation, and
// you call `yield` for each value and `finish` at the end. It is the usual
// way to turn callbacks, delegates or events into something you can loop over
// with for await.
//
// Run: ./run 76

// A stream fed by a task, with a short pause before each value.
let ticks = AsyncStream<Int> { continuation in
    let producer = Task {
        for n in 1...3 {
            try? await Task.sleep(for: .milliseconds(5))
            continuation.yield(n)
        }
        continuation.finish() // without this, the loop below would wait forever
    }
    // Runs when the stream is finished, or when the consumer stops listening.
    continuation.onTermination = { reason in
        producer.cancel()
        print("terminated: \(reason)")
    }
}

for await tick in ticks {
    print("tick \(tick)")
}
// The ticks print in order, but "terminated: finished" can show up before
// tick 3: finish() runs onTermination straight away, on the producer's side,
// while the loop is still reading values already waiting in the buffer. Two
// tasks print at once, so the exact order may vary between runs.

// makeStream gives you the stream and its continuation separately, which
// suits code where something else holds on to the continuation.
let (messages, sender) = AsyncStream.makeStream(of: String.self)

// An old-style class that reports events through a callback.
final class Doorbell: Sendable {
    let onRing: @Sendable (String) -> Void
    init(onRing: @escaping @Sendable (String) -> Void) { self.onRing = onRing }
    func ring(_ who: String) { onRing(who) }
}

let bell = Doorbell { who in sender.yield(who) }
bell.ring("postman")
bell.ring("neighbour")
sender.finish()

for await visitor in messages {
    print("at the door: \(visitor)") // postman, then neighbour
}

// Stopping early also ends the stream, once nothing holds on to it any
// more. Here the stream is local to a function, so it goes away when the
// function returns.
func takeThree() async {
    let endless = AsyncStream<Int> { continuation in
        let producer = Task {
            var n = 0
            while !Task.isCancelled {
                n += 1
                continuation.yield(n)
                try? await Task.sleep(for: .milliseconds(1))
            }
        }
        continuation.onTermination = { reason in
            producer.cancel() // stops the endless producer
            print("terminated: \(reason)")
        }
    }
    for await n in endless {
        print("got \(n)")
        if n == 3 { break }
    }
}
await takeThree()
// got 1, got 2, got 3, terminated: cancelled

// TRY IT: make a stream that yields the letters of a word, one every 2 ms.
