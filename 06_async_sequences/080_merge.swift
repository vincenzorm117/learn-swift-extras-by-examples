// 080: merge: several sequences as one
//
// `merge` from swift-async-algorithms takes two or three async sequences of
// the same element type, and gives one sequence with every value from all of
// them, in the order they arrive. It ends when all of them have ended. Use it
// to handle events from several sources in a single loop.
//
// Run: ./run 80

import AsyncAlgorithms

// A stream that gives each value at a set time, in milliseconds from now.
// Later lessons in this section use the same helper.
func timed<T: Sendable>(_ events: [(ms: Int, value: T)]) -> AsyncStream<T> {
    AsyncStream { continuation in
        let producer = Task {
            let start = ContinuousClock.now
            for event in events {
                try? await Task.sleep(until: start + .milliseconds(event.ms), clock: .continuous)
                continuation.yield(event.value)
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in producer.cancel() }
    }
}

let keyboard = timed([(0, "key A"), (40, "key B")])
let mouse = timed([(20, "click"), (60, "scroll")])

for await event in merge(keyboard, mouse) {
    print(event)
}
// key A, click, key B, scroll: in the order they happened

// The sequences must have the same element type. To merge different kinds
// of events, map each one into a shared enum first.
enum Event: Sendable {
    case tick(Int)
    case message(String)
}

let ticks = timed([(0, 1), (10, 2), (20, 3)]).map { Event.tick($0) }
let messages = timed([(5, "hello")]).map { Event.message($0) }
let timer = timed([(15, 100)]).map { Event.tick($0) }

var tickCount = 0
var texts: [String] = []
for await event in merge(ticks, messages, timer) {
    switch event {
    case .tick: tickCount += 1
    case .message(let text): texts.append(text)
    }
}
print(tickCount, texts) // 4 ["hello"]

// Strings and numbers cannot be merged as they are.
// merge(keyboard, [1, 2].async) // ERROR: cannot convert value of type 'Int' to expected element type 'String'

// TRY IT: add a third source to the first merge, such as touches at 10 and
// 50 ms.
