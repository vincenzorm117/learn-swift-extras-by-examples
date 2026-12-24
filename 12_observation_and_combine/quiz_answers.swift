// Worked answers for quiz 12: Observation and Combine
//
// There is often more than one good answer. If the checks pass, yours is fine.

import Combine
import Foundation
import Observation
import Synchronization

// 1. Finish deposit: add the amount to balance and append it to history.
// (Lesson 146)
@Observable
final class Account {
    var balance = 0
    var history: [Int] = []

    func deposit(_ amount: Int) {
        balance += amount
        history.append(amount)
    }
}

// 2. Make each deposit in turn, watching `balance` with
// withObservationTracking the whole time: track again after each change.
// Return how many times onChange was called. (Lesson 147)
func trackedDeposits(_ account: Account, amounts: [Int]) -> Int {
    let calls = Mutex(0) // onChange is @Sendable, so the count needs a lock
    for amount in amounts {
        withObservationTracking {
            _ = account.balance
        } onChange: {
            calls.withLock { $0 += 1 }
        }
        account.deposit(amount)
    }
    return calls.withLock { $0 }
}

// 3. Return true if a change to `history` calls onChange when the tracking
// closure reads only `balance`. Find out by trying it. (Lesson 147)
func historyChangeNotifies() -> Bool {
    let account = Account()
    let called = Mutex(false)
    withObservationTracking {
        _ = account.balance
    } onChange: {
        called.withLock { $0 = true }
    }
    account.history.append(1)
    return called.withLock { $0 }
}

@MainActor
@Observable
final class Meter {
    var value = 0
}

// 4. Return the first `count` values that Observations gives for
// `meter.value`, including the one it starts with. (Lesson 148)
@MainActor
func readings(of meter: Meter, count: Int) async -> [Int] {
    var result: [Int] = []
    for await value in Observations({ meter.value }) {
        result.append(value)
        if result.count == count { break }
    }
    return result
}

// 5. Return a publisher that sends n doubled, once. (Lesson 149)
func justDoubled(_ n: Int) -> AnyPublisher<Int, Never> {
    Just(n * 2).eraseToAnyPublisher()
}

// 6. Return a publisher that sends each character of the text. (Lesson 149)
func letters(_ text: String) -> AnyPublisher<Character, Never> {
    text.publisher.eraseToAnyPublisher()
}

// 7. Subscribe with sink and return every value the publisher sends. The
// publisher sends them all at once, so they are there when sink returns.
// (Lesson 150)
func collectAll<P: Publisher>(_ publisher: P) -> [P.Output] where P.Failure == Never {
    var values: [P.Output] = []
    _ = publisher.sink { values.append($0) }
    return values
}

// 8. Return "finished" or "failed", depending on how the publisher completes.
// (Lesson 150)
func howItEnds<P: Publisher>(_ publisher: P) -> String {
    var result = "still running"
    _ = publisher.sink(
        receiveCompletion: { completion in
            switch completion {
            case .finished: result = "finished"
            case .failure: result = "failed"
            }
        },
        receiveValue: { _ in }
    )
    return result
}

// 9. Finish the scoreboard. `scores` lets others listen to the total, which
// starts at 0; add(_:) adds points to it. (Lesson 151)
final class Scoreboard {
    private let total = CurrentValueSubject<Int, Never>(0)

    var scores: AnyPublisher<Int, Never> {
        total.eraseToAnyPublisher()
    }

    func add(_ points: Int) {
        total.value += points
    }
}

// 10. Return the running totals of the numbers, using Combine's scan.
// (Lesson 152)
func runningTotals(_ numbers: [Int]) -> [Int] {
    collectAll(numbers.publisher.scan(0, +))
}

// 11. Return the squares of the even numbers, in order. (Lesson 152)
func evenSquares(_ numbers: [Int]) -> [Int] {
    collectAll(numbers.publisher.filter { $0.isMultiple(of: 2) }.map { $0 * $0 })
}

// 12. Drop words that repeat the word just before them. (Lesson 152)
func withoutRepeats(_ words: [String]) -> [String] {
    collectAll(words.publisher.removeDuplicates())
}

// 13. Group the numbers in twos; a last one alone is a group too.
// (Lesson 152)
func pairs(_ numbers: [Int]) -> [[Int]] {
    collectAll(numbers.publisher.collect(2))
}

// 14. Zip the letters with the numbers, giving "a1", "b2" and so on.
// (Lesson 153)
func zipped(_ letters: [String], _ numbers: [Int]) -> [String] {
    collectAll(letters.publisher.zip(numbers.publisher).map { "\($0)\($1)" })
}

// 15. Two PassthroughSubject<Int, Never>, "a" and "b". Each event sends its
// number to the subject it names, in order. Return what combineLatest(a, b)
// sends, as the sum of each pair. (Lesson 153)
func combinedSums(_ events: [(String, Int)]) -> [Int] {
    let a = PassthroughSubject<Int, Never>()
    let b = PassthroughSubject<Int, Never>()
    var sums: [Int] = []
    let subscription = a.combineLatest(b).sink { sums.append($0 + $1) }
    for (name, value) in events {
        if name == "a" { a.send(value) } else { b.send(value) }
    }
    subscription.cancel()
    return sums
}

// 16. Work out by hand what debounce lets through. Each event is (time in
// seconds, value), in time order. A value passes if no other event comes
// within `quiet` seconds after it; the last one always passes. (Lesson 154)
func debounced(_ events: [(Double, String)], quiet: Double) -> [String] {
    var result: [String] = []
    for (index, event) in events.enumerated() {
        let isLast = index == events.count - 1
        if isLast || events[index + 1].0 - event.0 >= quiet {
            result.append(event.1)
        }
    }
    return result
}

// 17. Turn each text into a number, with 0 for any that is not one, and keep
// going after a bad one. Use Int(_:) inside tryMap and handle the error per
// value. (Lesson 155)
struct NotANumber: Error {}

func numbersOrZero(_ texts: [String]) -> [Int] {
    collectAll(texts.publisher.flatMap { text in
        Just(text)
            .tryMap { text -> Int in
                guard let n = Int(text) else { throw NotANumber() }
                return n
            }
            .replaceError(with: 0)
    })
}

// 18. Turn the texts into numbers until the first one that is not a number.
// Return the numbers before it, and whether it failed. Do not use flatMap
// this time. (Lesson 155)
func numbersUntilError(_ texts: [String]) -> ([Int], Bool) {
    var values: [Int] = []
    var failed = false
    _ = texts.publisher
        .tryMap { text -> Int in
            guard let n = Int(text) else { throw NotANumber() }
            return n
        }
        .sink(
            receiveCompletion: { if case .failure = $0 { failed = true } },
            receiveValue: { values.append($0) }
        )
    return (values, failed)
}

// 19. Add up the numbers by reading the publisher's `values` with for await.
// (Lesson 156)
func sumOfValues(_ numbers: [Int]) async -> Int {
    var total = 0
    for await n in numbers.publisher.values {
        total += n
    }
    return total
}

// 20. Post a notification for each name in `posted`, on your own
// NotificationCenter(), and return how many of them were named `wanted`.
// Count them with publisher(for:). (Lesson 157)
func countPosts(of wanted: Notification.Name, among posted: [Notification.Name]) -> Int {
    let center = NotificationCenter()
    var count = 0
    let subscription = center.publisher(for: wanted).sink { _ in count += 1 }
    for name in posted {
        center.post(name: name, object: nil)
    }
    subscription.cancel()
    return count
}
