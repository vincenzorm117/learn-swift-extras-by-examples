// Worked answers for quiz 5: Concurrency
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

// 1. Sleep for 1 millisecond, then return n doubled. (Lesson 054)
func doubleLater(_ n: Int) async -> Int {
    try? await Task.sleep(for: .milliseconds(1))
    return n * 2
}

struct DivisionByZero: Error, Equatable {}

// 2. Return a divided by b, or throw DivisionByZero when b is 0. Sleep for 1
// millisecond first. (Lesson 054)
func divideLater(_ a: Int, by b: Int) async throws -> Int {
    try await Task.sleep(for: .milliseconds(1))
    guard b != 0 else { throw DivisionByZero() }
    return a / b
}

// 3. Return the sum of doubleLater(a) and doubleLater(b), one after the
// other. (Lesson 055)
func sumOfDoubles(_ a: Int, _ b: Int) async -> Int {
    let x = await doubleLater(a)
    let y = await doubleLater(b)
    return x + y
}

// 4. The same for three numbers, but run the three doubleLater calls at the
// same time with async let. (Lesson 056)
func sumOfDoublesTogether(_ a: Int, _ b: Int, _ c: Int) async -> Int {
    async let x = doubleLater(a)
    async let y = doubleLater(b)
    async let z = doubleLater(c)
    return await x + y + z
}

// 5. Start a Task that returns doubleLater(n), and return its handle without
// waiting. (Lesson 057)
func startDoubling(_ n: Int) -> Task<Int, Never> {
    Task { await doubleLater(n) }
}

// 6. Double every number with doubleLater, all at the same time in a task
// group. Return the results sorted from smallest to largest. (Lesson 058)
func doubleAll(_ numbers: [Int]) async -> [Int] {
    await withTaskGroup(of: Int.self) { group in
        for n in numbers {
            group.addTask { await doubleLater(n) }
        }
        var results: [Int] = []
        for await result in group { results.append(result) }
        return results.sorted()
    }
}

// 7. Divide 100 by each number with divideLater, in a throwing task group,
// and return the sum of the results. Any error is thrown on. (Lesson 058)
func sumOfShares(_ divisors: [Int]) async throws -> Int {
    try await withThrowingTaskGroup(of: Int.self) { group in
        for d in divisors {
            group.addTask { try await divideLater(100, by: d) }
        }
        var total = 0
        for try await share in group { total += share }
        return total
    }
}

// 8. Count from 1 up to `limit`, sleeping 1 ms before each step, and return
// how many steps were made. Check Task.isCancelled before each step and stop
// early if it is set. (Lesson 059)
func countSteps(limit: Int) async -> Int {
    var steps = 0
    for _ in 0..<limit {
        if Task.isCancelled { break }
        try? await Task.sleep(for: .milliseconds(1))
        steps += 1
    }
    return steps
}

// 9. Return "done", but call Task.checkCancellation() first, so a cancelled
// task throws CancellationError instead. (Lesson 059)
func finishUnlessCancelled() async throws -> String {
    try Task.checkCancellation()
    return "done"
}

struct TimedOut: Error {}

// 10. Run `work`, but throw TimedOut if it takes longer than `limit`. Race it
// against a sleep in a throwing task group. (Lesson 060)
func withTimeout(_ limit: Duration, _ work: @escaping @Sendable () async throws -> Int) async throws -> Int {
    try await withThrowingTaskGroup(of: Int.self) { group in
        group.addTask { try await work() }
        group.addTask {
            try await Task.sleep(for: limit)
            throw TimedOut()
        }
        let first = try await group.next()!
        group.cancelAll()
        return first
    }
}

// 11. Finish this actor: increment() adds one to `value`. (Lesson 061)
actor Counter {
    private(set) var value = 0

    func increment() {
        value += 1
    }
}

// 12. Finish this actor: spend(_:) takes the amount from the balance and
// returns true, or returns false and changes nothing if there is not enough.
// (Lesson 061)
actor Wallet {
    private(set) var balance: Int

    init(balance: Int) { self.balance = balance }

    func spend(_ amount: Int) -> Bool {
        guard amount <= balance else { return false }
        balance -= amount
        return true
    }
}

// 13. Finish this cache. value(for:) returns "value of KEY", made by the slow
// `fetch` below. Callers who ask for the same key at the same time must share
// one fetch: count each fetch in `fetches`. Remember the work before you
// await it. (Lesson 062)
actor Loader {
    private var inProgress: [String: Task<String, Never>] = [:]
    private(set) var fetches = 0

    private func fetch(_ key: String) async -> String {
        fetches += 1
        try? await Task.sleep(for: .milliseconds(5))
        return "value of \(key)"
    }

    func value(for key: String) async -> String {
        if let task = inProgress[key] {
            return await task.value
        }
        let task = Task { await fetch(key) }
        inProgress[key] = task
        return await task.value
    }
}

// 14. Return "main" when called from the main actor, "none" when called from
// no actor, and "other" from any other actor. The default argument gives you
// the caller's actor. (Lesson 066)
func callerKind(_ isolation: isolated (any Actor)? = #isolation) -> String {
    guard let isolation else { return "none" }
    return isolation is MainActor ? "main" : "other"
}

actor Probe {
    func kind() -> String { callerKind() }
}

actor Tally {
    var total = 0
}

// 15. Add every number to the tally. The tally parameter is `isolated`, so
// this function runs on it and can change `total` directly. (Lesson 066)
func addAll(_ numbers: [Int], to tally: isolated Tally) {
    for n in numbers { tally.total += n }
}

enum Session {
    @TaskLocal static var user = "guest"
}

// 16. Return "Hello, USER!" using the task-local Session.user. (Lesson 067)
func sessionGreeting() -> String {
    "Hello, \(Session.user)!"
}

// 17. Return sessionGreeting() as if `name` were the user, by setting
// Session.user with withValue. (Lesson 067)
func greeting(as name: String) -> String {
    Session.$user.withValue(name) { sessionGreeting() }
}

// An old API that calls back later on another thread.
func legacyTriple(_ n: Int, completion: @escaping @Sendable (Int) -> Void) {
    DispatchQueue.global().asyncAfter(deadline: .now() + .milliseconds(1)) {
        completion(n * 3)
    }
}

struct NotANumber: Error, Equatable { let text: String }

// Another, which may fail.
func legacyParse(_ text: String, completion: @escaping @Sendable (Result<Int, NotANumber>) -> Void) {
    DispatchQueue.global().async {
        if let n = Int(text) {
            completion(.success(n))
        } else {
            completion(.failure(NotANumber(text: text)))
        }
    }
}

// 18. Wrap legacyTriple in an async function with a continuation. (Lesson
// 068)
func triple(_ n: Int) async -> Int {
    await withCheckedContinuation { continuation in
        legacyTriple(n) { continuation.resume(returning: $0) }
    }
}

// 19. Wrap legacyParse in an async throwing function. (Lesson 068)
func parse(_ text: String) async throws -> Int {
    try await withCheckedThrowingContinuation { continuation in
        legacyParse(text) { continuation.resume(with: $0) }
    }
}

// 20. Finish this class. record(_:) adds one to the count for the name, and
// count(of:) reads it (0 for a name never recorded). Use the Mutex.
// (Lesson 069)
final class NameCounts: Sendable {
    private let counts = Mutex<[String: Int]>([:])

    func record(_ name: String) {
        counts.withLock { $0[name, default: 0] += 1 }
    }

    func count(of name: String) -> Int {
        counts.withLock { $0[name] ?? 0 }
    }
}

// 21. Finish this class with the Atomic: hit() adds one, and total reads the
// current value. (Lesson 069)
final class HitCounter: Sendable {
    private let hits = Atomic<Int>(0)

    func hit() {
        hits.wrappingAdd(1, ordering: .relaxed)
    }

    var total: Int {
        hits.load(ordering: .relaxed)
    }
}

// 22. Inside Session.$user.withValue("admin"), start a detached task that
// returns Session.user, and return what it saw. (Lesson 070)
func userSeenByDetachedTask() async -> String {
    await Session.$user.withValue("admin") {
        await Task.detached { Session.user }.value
    }
}

// Keeps track of how many jobs run at once.
actor Gauge {
    private var running = 0
    private(set) var most = 0

    func enter() {
        running += 1
        most = max(most, running)
    }

    func leave() { running -= 1 }
}

// 23. Square every number in a task group, but never with more than `width`
// child tasks running at once. Each child calls gauge.enter(), sleeps 2 ms,
// then calls gauge.leave() before it returns its square. Return the squares
// sorted. (Lesson 073)
func squaresLimited(_ numbers: [Int], width: Int, gauge: Gauge) async -> [Int] {
    await withTaskGroup(of: Int.self) { group in
        var pending = numbers[...]
        var results: [Int] = []

        func startNext() {
            guard let n = pending.popFirst() else { return }
            group.addTask {
                await gauge.enter()
                try? await Task.sleep(for: .milliseconds(2))
                await gauge.leave()
                return n * n
            }
        }

        for _ in 0..<width { startNext() }
        while let square = await group.next() {
            results.append(square)
            startNext()
        }
        return results.sorted()
    }
}
