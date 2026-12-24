// 081: zip and combineLatest
//
// `zip` pairs values up: the first of each, then the second of each, and so
// on, waiting for both sides. It ends when either side ends. `combineLatest`
// instead gives a new pair every time either side changes, using the latest
// value from the other side. It starts once both sides have given a value.
//
// Run: ./run 81

import AsyncAlgorithms

// The helper from lesson 080: each value at a set time.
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

// zip: one from each side, matched in order, whatever the timing.
let names = ["Ada", "Grace", "Linus"].async
let scores = timed([(30, 90), (5, 75)].sorted { $0.ms < $1.ms }) // 75 then 90
for await (name, score) in zip(names, scores) {
    print(name, score) // Ada 75, Grace 90: Linus has no partner
}

// combineLatest: every change, with the latest of the other side.
let temperature = timed([(0, 20), (40, 22), (80, 23)])
let humidity = timed([(20, 50), (60, 55)])

for await (t, h) in combineLatest(temperature, humidity) {
    print("\(t) C, \(h) %")
}
// 20 C, 50 % (at 20 ms, once both have a value)
// 22 C, 50 % (40 ms)
// 22 C, 55 % (60 ms)
// 23 C, 55 % (80 ms)

// zip also takes three sequences, and gives triples.
for await (a, b, c) in zip([1, 2].async, ["x", "y"].async, [true, false].async) {
    print(a, b, c) // 1 x true, then 2 y false
}

// TRY IT: zip `names` with `(1...).async` to number them.
