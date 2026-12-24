// 150: Subscribers and AnyCancellable
//
// A subscriber receives the values and the completion. `sink` makes one from
// closures; `assign(to:on:)` writes each value into a property. Both return an
// AnyCancellable: the subscription lasts while you keep it, and ends when you
// call cancel() or when it is released. For values that arrive later, store
// it, or the subscription ends at once.
//
// Run: ./run 150

import Combine

// sink with both closures: completion is .finished or .failure(error).
_ = ["a", "b"].publisher.sink(
    receiveCompletion: { completion in print("completion:", completion) },
    receiveValue: { value in print("value:", value) }
)
// value: a
// value: b
// completion: finished

// assign(to:on:) sets a property of an object for each value.
final class Thermometer {
    var reading = 0.0
}
let thermometer = Thermometer()
_ = [18.5, 19.0, 21.5].publisher.assign(to: \.reading, on: thermometer)
print(thermometer.reading) // 21.5, the last value

// A publisher that never ends by itself, so we can see the cancelling.
// handleEvents lets us watch what happens to a subscription.
let endless = Empty<Int, Never>(completeImmediately: false)
    .handleEvents(receiveCancel: { print("cancelled") })

let subscription = endless.sink { _ in }
subscription.cancel() // cancelled

// Releasing an AnyCancellable cancels too.
do {
    let shortLived = endless.sink { _ in }
    _ = shortLived
    print("leaving the block")
} // cancelled: shortLived is released here

// Keep many in a set; they all end when the set is emptied or released.
var subscriptions = Set<AnyCancellable>()
endless.sink { _ in }.store(in: &subscriptions)
endless.sink { _ in }.store(in: &subscriptions)
print(subscriptions.count) // 2
subscriptions.removeAll()  // cancelled, cancelled

// TRY IT: store the first sink above in `subscriptions` too. Does its output
// change? Why not?
