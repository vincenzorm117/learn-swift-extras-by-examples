// 151: Subjects: publishers you send to by hand
//
// A subject is a publisher with a `send` method, a bridge from ordinary code
// into Combine. PassthroughSubject passes each value on to whoever is
// subscribed at that moment. CurrentValueSubject also keeps the latest value,
// gives it to each new subscriber, and lets you read it as `.value`.
//
// Run: ./run 151

import Combine

var subscriptions = Set<AnyCancellable>()

let clicks = PassthroughSubject<String, Never>()
clicks.send("lost") // nobody is subscribed yet, so this goes nowhere

clicks.sink { print("click:", $0) }.store(in: &subscriptions)
clicks.send("ok")     // click: ok
clicks.send("cancel") // click: cancel

let volume = CurrentValueSubject<Int, Never>(5)
volume.sink { print("volume:", $0) }.store(in: &subscriptions) // volume: 5 at once
volume.send(7)                // volume: 7
volume.value = 9              // volume: 9 (setting value sends it)
print("read back:", volume.value) // read back: 9

// After a completion, a subject sends nothing more.
clicks.sink(receiveCompletion: { print("clicks:", $0) }, receiveValue: { _ in })
    .store(in: &subscriptions)
clicks.send(completion: .finished) // clicks: finished
clicks.send("too late")            // ignored by everyone

// Hand out a subject as AnyPublisher, so others can listen but not send.
final class Counter {
    private let subject = CurrentValueSubject<Int, Never>(0)
    var counts: AnyPublisher<Int, Never> { subject.eraseToAnyPublisher() }
    func increment() { subject.value += 1 }
}

let counter = Counter()
counter.counts.sink { print("count:", $0) }.store(in: &subscriptions) // count: 0
counter.increment() // count: 1
counter.increment() // count: 2
// counter.counts.send(10) // ERROR: value of type 'AnyPublisher<Int, Never>' has no member 'send'

// TRY IT: add a `reset()` method to Counter, and call it.
