// 083: AsyncChannel: back pressure
//
// An AsyncChannel is like an AsyncStream with no buffer at all: `send`
// suspends until a reader takes the value. So a fast producer cannot get ahead
// of a slow consumer; it is held back. This is called back pressure. Call
// `finish()` to end the channel; readers then see the end of the sequence.
//
// Run: ./run 83

import AsyncAlgorithms

let channel = AsyncChannel<String>()

// The producer: each send waits until the consumer below takes the value.
let producer = Task {
    for job in ["wash", "dry", "fold"] {
        print("sending \(job)")
        await channel.send(job)
        print("sent \(job)")
    }
    channel.finish()
}

for await job in channel {
    print("working on \(job)")
    try? await Task.sleep(for: .milliseconds(10)) // the slow part
}
await producer.value
// The exact order of the lines can vary, but "sending fold" never comes
// before "working on wash": the producer waits at each send until the loop
// takes the job, so it is never more than one job ahead.

// Several tasks may send into one channel. AsyncThrowingChannel works the
// same way, and can also fail(_:) with an error.
let results = AsyncChannel<Int>()
let senders = Task {
    await withTaskGroup(of: Void.self) { group in
        for n in 1...3 {
            group.addTask { await results.send(n * 10) }
        }
    }
    results.finish()
}
var received: [Int] = []
for await value in results { received.append(value) }
await senders.value
print(received.sorted()) // [10, 20, 30]

// TRY IT: give the channel two readers in a task group. Does each job reach
// one reader or both?
