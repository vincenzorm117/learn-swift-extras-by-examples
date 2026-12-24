// Worked answers for quiz 6: Async sequences
//
// There is often more than one good answer. If the checks pass, yours is fine.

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
    var result: [Int] = []
    for await n in numbers.async { result.append(n) }
    return result
}

// 2. Add up the numbers of `numbers.async` until the first negative one, and
// stop there. (Lesson 074)
func sumUntilNegative(_ numbers: [Int]) async -> Int {
    var total = 0
    for await n in numbers.async {
        if n < 0 { break }
        total += n
    }
    return total
}

// 3. Finish this async sequence: it gives 1, 2, ... up to `limit`, then ends.
// (Lesson 075)
struct CountUp: AsyncSequence {
    let limit: Int

    struct Iterator: AsyncIteratorProtocol {
        let limit: Int
        var current = 0

        mutating func next() async -> Int? {
            guard current < limit else { return nil }
            current += 1
            return current
        }
    }

    func makeAsyncIterator() -> Iterator {
        Iterator(limit: limit)
    }
}

// 4. Return an AsyncStream that yields the even numbers from 0 up to n
// (including n if it is even), then finishes. (Lesson 076)
func evens(upTo n: Int) -> AsyncStream<Int> {
    AsyncStream { continuation in
        for value in stride(from: 0, through: n, by: 2) {
            continuation.yield(value)
        }
        continuation.finish()
    }
}

// 5. Return an AsyncStream fed by a Task: it yields n, n - 1, ... down to 1,
// sleeping 1 ms before each, then finishes. Cancel the task in
// onTermination. (Lesson 076)
func countdown(from n: Int) -> AsyncStream<Int> {
    AsyncStream { continuation in
        let producer = Task {
            for value in stride(from: n, through: 1, by: -1) {
                try? await Task.sleep(for: .milliseconds(1))
                continuation.yield(value)
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in producer.cancel() }
    }
}

struct BadNumber: Error, Equatable { let text: String }

// 6. Return a stream of the texts as numbers. At the first text that is not
// a number, finish the stream by throwing BadNumber. (Lesson 077)
func numbers(from texts: [String]) -> AsyncThrowingStream<Int, any Error> {
    AsyncThrowingStream { continuation in
        for text in texts {
            guard let n = Int(text) else {
                continuation.finish(throwing: BadNumber(text: text))
                return
            }
            continuation.yield(n)
        }
        continuation.finish()
    }
}

// 7. Add up a throwing stream. Return nil if it fails. (Lesson 077)
func sum(of stream: AsyncThrowingStream<Int, any Error>) async -> Int? {
    var total = 0
    do {
        for try await n in stream { total += n }
        return total
    } catch {
        return nil
    }
}

// 8. Yield every value into a stream that keeps only the newest 2, finish it,
// and only then read it. Return what was read. (Lesson 078)
func keepNewestTwo(_ values: [Int]) async -> [Int] {
    let (stream, continuation) = AsyncStream.makeStream(of: Int.self, bufferingPolicy: .bufferingNewest(2))
    for v in values { continuation.yield(v) }
    continuation.finish()
    var result: [Int] = []
    for await v in stream { result.append(v) }
    return result
}

// 9. The same, but report how many values were dropped by a stream that keeps
// the oldest 3. Look at what yield returns. (Lesson 078)
func droppedCount(_ values: [Int]) -> Int {
    let (stream, continuation) = AsyncStream.makeStream(of: Int.self, bufferingPolicy: .bufferingOldest(3))
    var dropped = 0
    for v in values {
        if case .dropped = continuation.yield(v) { dropped += 1 }
    }
    continuation.finish()
    _ = stream
    return dropped
}

// 10. Keep the words longer than three letters, in upper case. Use filter and
// map on `words.async`. (Lesson 079)
func longWordsShouted(_ words: [String]) async -> [String] {
    var result: [String] = []
    for await word in words.async.filter({ $0.count > 3 }).map({ $0.uppercased() }) {
        result.append(word)
    }
    return result
}

// 11. Return the first number over the limit, or nil. (Lesson 079)
func firstOver(_ limit: Int, in numbers: [Int]) async -> Int? {
    await numbers.async.first { $0 > limit }
}

// 12. Return the product of the numbers with reduce. (Lesson 079)
func product(_ numbers: [Int]) async -> Int {
    await numbers.async.reduce(1, *)
}

// 13. Merge the two arrays, as async sequences, and return all the values
// sorted. (Lesson 080)
func mergedSorted(_ a: [Int], _ b: [Int]) async -> [Int] {
    var all: [Int] = []
    for await n in merge(a.async, b.async) { all.append(n) }
    return all.sorted()
}

// 14. Zip names with ages, as async sequences, giving "NAME AGE" for each
// pair. Extra names or ages are left out. (Lesson 081)
func nameAges(_ names: [String], _ ages: [Int]) async -> [String] {
    var result: [String] = []
    for await (name, age) in zip(names.async, ages.async) {
        result.append("\(name) \(age)")
    }
    return result
}

// 15. Debounce the stream: keep only values that are followed by a quiet
// spell of 30 ms. Return them in order. (Lesson 082)
func settled(_ events: AsyncStream<String>) async -> [String] {
    var result: [String] = []
    for await value in events.debounce(for: .milliseconds(30)) {
        result.append(value)
    }
    return result
}

// 16. Send every item into the channel, then finish it. (Lesson 083)
func sendAll(_ items: [String], to channel: AsyncChannel<String>) async {
    for item in items {
        await channel.send(item)
    }
    channel.finish()
}

// 17. Split the items into groups of `size`. (Lesson 084)
func groups(of size: Int, _ items: [Int]) async -> [[Int]] {
    var result: [[Int]] = []
    for await group in items.async.chunks(ofCount: size) { result.append(group) }
    return result
}

// 18. Split the items into runs of equal neighbours: [1, 1, 2, 1] gives
// [[1, 1], [2], [1]]. (Lesson 084)
func runs(_ items: [Int]) async -> [[Int]] {
    var result: [[Int]] = []
    for await run in items.async.chunked(by: { $0 == $1 }) { result.append(run) }
    return result
}

// 19. Count the lines of the file that contain `word`, reading it with
// url.lines. (Lesson 085)
func countLines(containing word: String, in url: URL) async throws -> Int {
    var count = 0
    for try await line in url.lines where line.contains(word) {
        count += 1
    }
    return count
}

// 20. Count the bytes of the file with url.resourceBytes. (Lesson 085)
func byteCount(of url: URL) async throws -> Int {
    var count = 0
    for try await _ in url.resourceBytes { count += 1 }
    return count
}

// 21. A small pipeline: drop readings outside 0..<100, group the rest in
// threes, and return the average of each group (with integer division; the
// last group may be short). (Lesson 086)
func averages(_ readings: [Int]) async -> [Int] {
    var result: [Int] = []
    let groups = readings.async
        .filter { (0..<100).contains($0) }
        .chunks(ofCount: 3)
    for await group in groups {
        result.append(group.reduce(0, +) / group.count)
    }
    return result
}
