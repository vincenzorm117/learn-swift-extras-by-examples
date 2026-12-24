// Quiz 12: Observation and Combine (lessons 146-157)
//
// Replace each todo() with your own code, then run: ./quiz 12
// Check just one challenge, such as number 3: ./quiz 12 3
// Worked answers: quiz_answers.swift, next to this file

import QuizSupport // todo(), check() and expect()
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
        todo()
    }
}

// 2. Make each deposit in turn, watching `balance` with
// withObservationTracking the whole time: track again after each change.
// Return how many times onChange was called. (Lesson 147)
func trackedDeposits(_ account: Account, amounts: [Int]) -> Int {
    todo()
}

// 3. Return true if a change to `history` calls onChange when the tracking
// closure reads only `balance`. Find out by trying it. (Lesson 147)
func historyChangeNotifies() -> Bool {
    todo()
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
    todo()
}

// 5. Return a publisher that sends n doubled, once. (Lesson 149)
func justDoubled(_ n: Int) -> AnyPublisher<Int, Never> {
    todo()
}

// 6. Return a publisher that sends each character of the text. (Lesson 149)
func letters(_ text: String) -> AnyPublisher<Character, Never> {
    todo()
}

// 7. Subscribe with sink and return every value the publisher sends. The
// publisher sends them all at once, so they are there when sink returns.
// (Lesson 150)
func collectAll<P: Publisher>(_ publisher: P) -> [P.Output] where P.Failure == Never {
    todo()
}

// 8. Return "finished" or "failed", depending on how the publisher completes.
// (Lesson 150)
func howItEnds<P: Publisher>(_ publisher: P) -> String {
    todo()
}

// 9. Finish the scoreboard. `scores` lets others listen to the total, which
// starts at 0; add(_:) adds points to it. (Lesson 151)
final class Scoreboard {
    private let total = CurrentValueSubject<Int, Never>(0)

    var scores: AnyPublisher<Int, Never> {
        todo()
    }

    func add(_ points: Int) {
        todo()
    }
}

// 10. Return the running totals of the numbers, using Combine's scan.
// (Lesson 152)
func runningTotals(_ numbers: [Int]) -> [Int] {
    todo()
}

// 11. Return the squares of the even numbers, in order. (Lesson 152)
func evenSquares(_ numbers: [Int]) -> [Int] {
    todo()
}

// 12. Drop words that repeat the word just before them. (Lesson 152)
func withoutRepeats(_ words: [String]) -> [String] {
    todo()
}

// 13. Group the numbers in twos; a last one alone is a group too.
// (Lesson 152)
func pairs(_ numbers: [Int]) -> [[Int]] {
    todo()
}

// 14. Zip the letters with the numbers, giving "a1", "b2" and so on.
// (Lesson 153)
func zipped(_ letters: [String], _ numbers: [Int]) -> [String] {
    todo()
}

// 15. Two PassthroughSubject<Int, Never>, "a" and "b". Each event sends its
// number to the subject it names, in order. Return what combineLatest(a, b)
// sends, as the sum of each pair. (Lesson 153)
func combinedSums(_ events: [(String, Int)]) -> [Int] {
    todo()
}

// 16. Work out by hand what debounce lets through. Each event is (time in
// seconds, value), in time order. A value passes if no other event comes
// within `quiet` seconds after it; the last one always passes. (Lesson 154)
func debounced(_ events: [(Double, String)], quiet: Double) -> [String] {
    todo()
}

// 17. Turn each text into a number, with 0 for any that is not one, and keep
// going after a bad one. Use Int(_:) inside tryMap and handle the error per
// value. (Lesson 155)
struct NotANumber: Error {}

func numbersOrZero(_ texts: [String]) -> [Int] {
    todo()
}

// 18. Turn the texts into numbers until the first one that is not a number.
// Return the numbers before it, and whether it failed. Do not use flatMap
// this time. (Lesson 155)
func numbersUntilError(_ texts: [String]) -> ([Int], Bool) {
    todo()
}

// 19. Add up the numbers by reading the publisher's `values` with for await.
// (Lesson 156)
func sumOfValues(_ numbers: [Int]) async -> Int {
    todo()
}

// 20. Post a notification for each name in `posted`, on your own
// NotificationCenter(), and return how many of them were named `wanted`.
// Count them with publisher(for:). (Lesson 157)
func countPosts(of wanted: Notification.Name, among posted: [Notification.Name]) -> Int {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "deposit") {
    let account = Account()
    account.deposit(10)
    account.deposit(5)
    expect(account.balance, 15)
    expect(account.history, [10, 5])
}

check(2, "trackedDeposits") {
    expect(trackedDeposits(Account(), amounts: [1, 2, 3]), 3)
    expect(trackedDeposits(Account(), amounts: []), 0)
}

check(3, "historyChangeNotifies") {
    expect(historyChangeNotifies(), false)
}

check(4, "readings") {
    let meter = Meter()
    let values = waitFor {
        let changer = Task {
            for value in [1, 2, 3] {
                try await Task.sleep(for: .milliseconds(30))
                meter.value = value
            }
        }
        let result = await readings(of: meter, count: 4)
        changer.cancel()
        return result
    }
    expect(values, [0, 1, 2, 3])
}

check(5, "justDoubled") {
    expect(collectAll(justDoubled(21)), [42])
}

check(6, "letters") {
    expect(collectAll(letters("abc")), ["a", "b", "c"])
    expect(collectAll(letters("")), [])
}

check(7, "collectAll") {
    expect(collectAll([1, 2, 3].publisher), [1, 2, 3])
    expect(collectAll(Just("x")), ["x"])
    expect(collectAll(Empty<Int, Never>()), [])
}

check(8, "howItEnds") {
    expect(howItEnds(Just(1)), "finished")
    expect(howItEnds(Fail<Int, NotANumber>(error: NotANumber())), "failed")
}

check(9, "Scoreboard") {
    let board = Scoreboard()
    var seen: [Int] = []
    let subscription = board.scores.sink { seen.append($0) }
    board.add(3)
    board.add(4)
    subscription.cancel()
    board.add(100)
    expect(seen, [0, 3, 7])
}

check(10, "runningTotals") {
    expect(runningTotals([1, 2, 3, 4]), [1, 3, 6, 10])
    expect(runningTotals([]), [])
}

check(11, "evenSquares") {
    expect(evenSquares([1, 2, 3, 4, 5, 6]), [4, 16, 36])
}

check(12, "withoutRepeats") {
    expect(withoutRepeats(["a", "a", "b", "a", "a", "a", "c"]), ["a", "b", "a", "c"])
}

check(13, "pairs") {
    expect(pairs([1, 2, 3, 4, 5]), [[1, 2], [3, 4], [5]])
}

check(14, "zipped") {
    expect(zipped(["a", "b", "c"], [1, 2]), ["a1", "b2"])
}

check(15, "combinedSums") {
    expect(combinedSums([("a", 1), ("a", 2), ("b", 10), ("a", 3), ("b", 20)]), [12, 13, 23])
    expect(combinedSums([("a", 1), ("a", 2)]), [])
}

check(16, "debounced") {
    let typing = [(0.0, "s"), (0.1, "sw"), (0.2, "swi"), (1.0, "swif"), (1.5, "swift")]
    expect(debounced(typing, quiet: 0.3), ["swi", "swif", "swift"])
    expect(debounced(typing, quiet: 0.6), ["swi", "swift"])
    expect(debounced([], quiet: 1), [])
}

check(17, "numbersOrZero") {
    expect(numbersOrZero(["1", "x", "3"]), [1, 0, 3])
}

check(18, "numbersUntilError") {
    expect(numbersUntilError(["1", "2", "x", "4"]), ([1, 2], true))
    expect(numbersUntilError(["5", "6"]), ([5, 6], false))
}

check(19, "sumOfValues") {
    expect(waitFor { await sumOfValues([1, 2, 3, 4]) }, 10)
}

check(20, "countPosts") {
    let ping = Notification.Name("ping")
    let pong = Notification.Name("pong")
    expect(countPosts(of: ping, among: [ping, pong, ping, ping]), 3)
    expect(countPosts(of: pong, among: [ping]), 0)
}

// The checks run on the main actor and cannot await, so this runs async code
// and keeps the main run loop turning until it has finished.
@MainActor
final class ResultBox<T> {
    var value: T?
}

@MainActor
func waitFor<T>(_ operation: @escaping @MainActor () async -> T) -> T {
    let box = ResultBox<T>()
    Task { box.value = await operation() }
    while box.value == nil {
        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
    }
    return box.value!
}

finish()
