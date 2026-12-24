// Quiz 6: Async sequences (lessons 074-086)
//
// Replace each todo() with your own code, then run: ./quiz 6
// Check just one challenge, such as number 3: ./quiz 6 3
// Worked answers: quiz_answers.swift, next to this file
//
// The checks run synchronously, so async answers are run through
// `runBlocking`, a small helper below.

import QuizSupport // todo(), check() and expect()
import AsyncAlgorithms
import Foundation
import Synchronization

// Runs async work off the main actor and blocks until it has finished, so
// that a synchronous check can use the result. There is nothing to change.
func runBlocking<T: Sendable>(_ work: @escaping @Sendable () async -> T) -> T {
    let result = Mutex<T?>(nil)
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        let value = await work()
        result.withLock { $0 = value }
        done.signal()
    }
    done.wait()
    return result.withLock { $0! }
}

// The helper from lesson 080: a stream that gives each value at a set time,
// in milliseconds from when it is made. There is nothing to change.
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

// Used by the checks: writes text to a new temporary file, runs body,
// then deletes the file. There is nothing to change.
func withTemporaryFile<T>(_ text: String, _ body: (URL) -> T) -> T {
    let url = FileManager.default.temporaryDirectory.appending(path: "quiz06-\(UUID().uuidString).txt")
    try? text.write(to: url, atomically: true, encoding: .utf8)
    defer { try? FileManager.default.removeItem(at: url) }
    return body(url)
}

// 1. Loop over `numbers.async` with for await, and return the numbers in an
// array. (Lesson 074)
func collect(_ numbers: [Int]) async -> [Int] {
    todo()
}

// 2. Add up the numbers of `numbers.async` until the first negative one, and
// stop there. (Lesson 074)
func sumUntilNegative(_ numbers: [Int]) async -> Int {
    todo()
}

// 3. Finish this async sequence: it gives 1, 2, ... up to `limit`, then ends.
// (Lesson 075)
struct CountUp: AsyncSequence {
    let limit: Int

    struct Iterator: AsyncIteratorProtocol {
        let limit: Int
        var current = 0

        mutating func next() async -> Int? {
            todo()
        }
    }

    func makeAsyncIterator() -> Iterator {
        Iterator(limit: limit)
    }
}

// 4. Return an AsyncStream that yields the even numbers from 0 up to n
// (including n if it is even), then finishes. (Lesson 076)
func evens(upTo n: Int) -> AsyncStream<Int> {
    todo()
}

// 5. Return an AsyncStream fed by a Task: it yields n, n - 1, ... down to 1,
// sleeping 1 ms before each, then finishes. Cancel the task in
// onTermination. (Lesson 076)
func countdown(from n: Int) -> AsyncStream<Int> {
    todo()
}

struct BadNumber: Error, Equatable { let text: String }

// 6. Return a stream of the texts as numbers. At the first text that is not
// a number, finish the stream by throwing BadNumber. (Lesson 077)
func numbers(from texts: [String]) -> AsyncThrowingStream<Int, any Error> {
    todo()
}

// 7. Add up a throwing stream. Return nil if it fails. (Lesson 077)
func sum(of stream: AsyncThrowingStream<Int, any Error>) async -> Int? {
    todo()
}

// 8. Yield every value into a stream that keeps only the newest 2, finish it,
// and only then read it. Return what was read. (Lesson 078)
func keepNewestTwo(_ values: [Int]) async -> [Int] {
    todo()
}

// 9. The same, but report how many values were dropped by a stream that keeps
// the oldest 3. Look at what yield returns. (Lesson 078)
func droppedCount(_ values: [Int]) -> Int {
    todo()
}

// 10. Keep the words longer than three letters, in upper case. Use filter and
// map on `words.async`. (Lesson 079)
func longWordsShouted(_ words: [String]) async -> [String] {
    todo()
}

// 11. Return the first number over the limit, or nil. (Lesson 079)
func firstOver(_ limit: Int, in numbers: [Int]) async -> Int? {
    todo()
}

// 12. Return the product of the numbers with reduce. (Lesson 079)
func product(_ numbers: [Int]) async -> Int {
    todo()
}

// 13. Merge the two arrays, as async sequences, and return all the values
// sorted. (Lesson 080)
func mergedSorted(_ a: [Int], _ b: [Int]) async -> [Int] {
    todo()
}

// 14. Zip names with ages, as async sequences, giving "NAME AGE" for each
// pair. Extra names or ages are left out. (Lesson 081)
func nameAges(_ names: [String], _ ages: [Int]) async -> [String] {
    todo()
}

// 15. Debounce the stream: keep only values that are followed by a quiet
// spell of 30 ms. Return them in order. (Lesson 082)
func settled(_ events: AsyncStream<String>) async -> [String] {
    todo()
}

// 16. Send every item into the channel, then finish it. (Lesson 083)
func sendAll(_ items: [String], to channel: AsyncChannel<String>) async {
    todo()
}

// 17. Split the items into groups of `size`. (Lesson 084)
func groups(of size: Int, _ items: [Int]) async -> [[Int]] {
    todo()
}

// 18. Split the items into runs of equal neighbours: [1, 1, 2, 1] gives
// [[1, 1], [2], [1]]. (Lesson 084)
func runs(_ items: [Int]) async -> [[Int]] {
    todo()
}

// 19. Count the lines of the file that contain `word`, reading it with
// url.lines. (Lesson 085)
func countLines(containing word: String, in url: URL) async throws -> Int {
    todo()
}

// 20. Count the bytes of the file with url.resourceBytes. (Lesson 085)
func byteCount(of url: URL) async throws -> Int {
    todo()
}

// 21. A small pipeline: drop readings outside 0..<100, group the rest in
// threes, and return the average of each group (with integer division; the
// last group may be short). (Lesson 086)
func averages(_ readings: [Int]) async -> [Int] {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "collect") {
    expect(runBlocking { await collect([3, 1, 2]) }, [3, 1, 2])
}

check(2, "sumUntilNegative") {
    expect(runBlocking { await sumUntilNegative([1, 2, 3, -1, 10]) }, 6)
    expect(runBlocking { await sumUntilNegative([4, 5]) }, 9)
}

check(3, "CountUp") {
    let values = runBlocking { () async -> [Int] in
        var all: [Int] = []
        for await n in CountUp(limit: 4) { all.append(n) }
        return all
    }
    expect(values, [1, 2, 3, 4])
    expect(runBlocking { await CountUp(limit: 0).contains(1) }, false)
}

check(4, "evens") {
    let values = runBlocking { () async -> [Int] in
        var all: [Int] = []
        for await n in evens(upTo: 7) { all.append(n) }
        return all
    }
    expect(values, [0, 2, 4, 6])
}

check(5, "countdown") {
    let values = runBlocking { () async -> [Int] in
        var all: [Int] = []
        for await n in countdown(from: 3) { all.append(n) }
        return all
    }
    expect(values, [3, 2, 1])
}

check(6, "numbers") {
    let result = runBlocking { () async -> [String] in
        var seen: [String] = []
        do {
            for try await n in numbers(from: ["1", "2", "x", "4"]) { seen.append("\(n)") }
        } catch {
            seen.append("error \((error as? BadNumber)?.text ?? "?")")
        }
        return seen
    }
    expect(result, ["1", "2", "error x"])
}

check(7, "sum") {
    let good = AsyncThrowingStream<Int, any Error> { c in
        c.yield(5); c.yield(6); c.finish()
    }
    let bad = AsyncThrowingStream<Int, any Error> { c in
        c.yield(5); c.finish(throwing: BadNumber(text: "?"))
    }
    expect(runBlocking { await sum(of: good) }, 11)
    expect(runBlocking { await sum(of: bad) }, nil)
}

check(8, "keepNewestTwo") {
    expect(runBlocking { await keepNewestTwo([1, 2, 3, 4]) }, [3, 4])
    expect(runBlocking { await keepNewestTwo([9]) }, [9])
}

check(9, "droppedCount") {
    expect(droppedCount([1, 2, 3, 4, 5]), 2)
    expect(droppedCount([1, 2]), 0)
}

check(10, "longWordsShouted") {
    expect(runBlocking { await longWordsShouted(["a", "swift", "is", "fast"]) }, ["SWIFT", "FAST"])
}

check(11, "firstOver") {
    expect(runBlocking { await firstOver(10, in: [3, 12, 40]) }, 12)
    expect(runBlocking { await firstOver(99, in: [3, 12]) }, nil)
}

check(12, "product") {
    expect(runBlocking { await product([2, 3, 4]) }, 24)
    expect(runBlocking { await product([]) }, 1)
}

check(13, "mergedSorted") {
    expect(runBlocking { await mergedSorted([5, 1], [4, 2, 3]) }, [1, 2, 3, 4, 5])
}

check(14, "nameAges") {
    expect(runBlocking { await nameAges(["Ada", "Alan", "Grace"], [36, 41]) }, ["Ada 36", "Alan 41"])
}

check(15, "settled") {
    let result = runBlocking {
        await settled(timed([(0, "a"), (5, "ab"), (10, "abc"), (100, "x"), (105, "xy")]))
    }
    expect(result, ["abc", "xy"])
}

check(16, "sendAll") {
    let received = runBlocking { () async -> [String] in
        let channel = AsyncChannel<String>()
        let sender = Task { await sendAll(["a", "b", "c"], to: channel) }
        var all: [String] = []
        for await item in channel { all.append(item) }
        await sender.value
        return all
    }
    expect(received, ["a", "b", "c"])
}

check(17, "groups") {
    expect(runBlocking { await groups(of: 2, [1, 2, 3, 4, 5]) }, [[1, 2], [3, 4], [5]])
}

check(18, "runs") {
    expect(runBlocking { await runs([1, 1, 2, 1, 1, 1]) }, [[1, 1], [2], [1, 1, 1]])
    expect(runBlocking { await runs([]) }, [])
}

check(19, "countLines") {
    let count = withTemporaryFile("red apple\ngreen pear\nred cherry\n") { url in
        runBlocking { (try? await countLines(containing: "red", in: url)) ?? -1 }
    }
    expect(count, 2)
}

check(20, "byteCount") {
    let count = withTemporaryFile("hello\n") { url in
        runBlocking { (try? await byteCount(of: url)) ?? -1 }
    }
    expect(count, 6)
}

check(21, "averages") {
    expect(runBlocking { await averages([10, 20, 30, 500, 40, -5, 50]) }, [20, 45])
}

finish()
