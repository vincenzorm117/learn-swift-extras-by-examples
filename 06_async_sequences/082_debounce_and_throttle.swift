// 082: debounce and throttle
//
// Some sources fire far too often: keystrokes, scrolling, sensor readings.
// `debounce(for:)` waits until the source has been quiet for a while, then
// gives only the last value: good for search-as-you-type. Throttling instead
// lets through at most one value per interval, however busy the source.
//
// Run: ./run 82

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

// Someone types "swift", pauses, then adds " ui".
let typing = timed([
    (0, "s"), (5, "sw"), (10, "swi"), (15, "swif"), (20, "swift"),
    (100, "swift "), (105, "swift u"), (110, "swift ui"),
])

// Search only once they stop for 40 ms.
for await text in typing.debounce(for: .milliseconds(40)) {
    print("search for \"\(text)\"")
}
// search for "swift", then search for "swift ui"

// A busy source: a value every 5 ms, 0 to 19, for about 100 ms.
let busy = timed((0..<20).map { (ms: $0 * 5, value: $0) })

// Throttle is still marked as not final in the package, so its name begins
// with an underscore. It lets through about one value per 30 ms.
var throttled: [Int] = []
for await n in busy._throttle(for: .milliseconds(30)) {
    throttled.append(n)
}
print(throttled.count < 8) // true: a handful of values, not 20
print(throttled.first ?? -1) // 0: the first value goes straight through

// `latest: false` keeps the first value of each interval instead of the
// last, which suits a button that should react to the first tap.

// TRY IT: change the debounce to 3 ms. What gets searched now?
