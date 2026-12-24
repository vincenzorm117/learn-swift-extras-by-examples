// Quiz 5: Concurrency (lessons 054-073)
//
// Replace each todo() with your own code, then run: ./quiz 5
// Check just one challenge, such as number 3: ./quiz 5 3
// Worked answers: quiz_answers.swift, next to this file
//
// The checks run synchronously, so async answers are run through
// `runBlocking`, a small helper below. Keep the sleeps short.

import QuizSupport // todo(), check() and expect()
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

// 1. Sleep for 1 millisecond, then return n doubled. (Lesson 054)
func doubleLater(_ n: Int) async -> Int {
    todo()
}

struct DivisionByZero: Error, Equatable {}

// 2. Return a divided by b, or throw DivisionByZero when b is 0. Sleep for 1
// millisecond first. (Lesson 054)
func divideLater(_ a: Int, by b: Int) async throws -> Int {
    todo()
}

// 3. Return the sum of doubleLater(a) and doubleLater(b), one after the
// other. (Lesson 055)
func sumOfDoubles(_ a: Int, _ b: Int) async -> Int {
    todo()
}

// 4. The same for three numbers, but run the three doubleLater calls at the
// same time with async let. (Lesson 056)
func sumOfDoublesTogether(_ a: Int, _ b: Int, _ c: Int) async -> Int {
    todo()
}

// 5. Start a Task that returns doubleLater(n), and return its handle without
// waiting. (Lesson 057)
func startDoubling(_ n: Int) -> Task<Int, Never> {
    todo()
}

// 6. Double every number with doubleLater, all at the same time in a task
// group. Return the results sorted from smallest to largest. (Lesson 058)
func doubleAll(_ numbers: [Int]) async -> [Int] {
    todo()
}

// 7. Divide 100 by each number with divideLater, in a throwing task group,
// and return the sum of the results. Any error is thrown on. (Lesson 058)
func sumOfShares(_ divisors: [Int]) async throws -> Int {
    todo()
}

// 8. Count from 1 up to `limit`, sleeping 1 ms before each step, and return
// how many steps were made. Check Task.isCancelled before each step and stop
// early if it is set. (Lesson 059)
func countSteps(limit: Int) async -> Int {
    todo()
}

// 9. Return "done", but call Task.checkCancellation() first, so a cancelled
// task throws CancellationError instead. (Lesson 059)
func finishUnlessCancelled() async throws -> String {
    todo()
}

struct TimedOut: Error {}

// 10. Run `work`, but throw TimedOut if it takes longer than `limit`. Race it
// against a sleep in a throwing task group. (Lesson 060)
func withTimeout(_ limit: Duration, _ work: @escaping @Sendable () async throws -> Int) async throws -> Int {
    todo()
}

// 11. Finish this actor: increment() adds one to `value`. (Lesson 061)
actor Counter {
    private(set) var value = 0

    func increment() {
        todo()
    }
}

// 12. Finish this actor: spend(_:) takes the amount from the balance and
// returns true, or returns false and changes nothing if there is not enough.
// (Lesson 061)
actor Wallet {
    private(set) var balance: Int

    init(balance: Int) { self.balance = balance }

    func spend(_ amount: Int) -> Bool {
        todo()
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
        todo()
    }
}

// 14. Return "main" when called from the main actor, "none" when called from
// no actor, and "other" from any other actor. The default argument gives you
// the caller's actor. (Lesson 066)
func callerKind(_ isolation: isolated (any Actor)? = #isolation) -> String {
    todo()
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
    todo()
}

enum Session {
    @TaskLocal static var user = "guest"
}

// 16. Return "Hello, USER!" using the task-local Session.user. (Lesson 067)
func sessionGreeting() -> String {
    todo()
}

// 17. Return sessionGreeting() as if `name` were the user, by setting
// Session.user with withValue. (Lesson 067)
func greeting(as name: String) -> String {
    todo()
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
    todo()
}

// 19. Wrap legacyParse in an async throwing function. (Lesson 068)
func parse(_ text: String) async throws -> Int {
    todo()
}

// 20. Finish this class. record(_:) adds one to the count for the name, and
// count(of:) reads it (0 for a name never recorded). Use the Mutex.
// (Lesson 069)
final class NameCounts: Sendable {
    private let counts = Mutex<[String: Int]>([:])

    func record(_ name: String) {
        todo()
    }

    func count(of name: String) -> Int {
        todo()
    }
}

// 21. Finish this class with the Atomic: hit() adds one, and total reads the
// current value. (Lesson 069)
final class HitCounter: Sendable {
    private let hits = Atomic<Int>(0)

    func hit() {
        todo()
    }

    var total: Int {
        todo()
    }
}

// 22. Inside Session.$user.withValue("admin"), start a detached task that
// returns Session.user, and return what it saw. (Lesson 070)
func userSeenByDetachedTask() async -> String {
    todo()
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
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "doubleLater") {
    expect(runBlocking { await doubleLater(21) }, 42)
}

check(2, "divideLater") {
    expect(runBlocking { try? await divideLater(10, by: 2) }, 5)
    let error = runBlocking { () async -> DivisionByZero? in
        do {
            _ = try await divideLater(1, by: 0)
            return nil
        } catch {
            return error as? DivisionByZero
        }
    }
    expect(error, DivisionByZero())
}

check(3, "sumOfDoubles") {
    expect(runBlocking { await sumOfDoubles(2, 3) }, 10)
}

check(4, "sumOfDoublesTogether") {
    expect(runBlocking { await sumOfDoublesTogether(1, 2, 3) }, 12)
}

check(5, "startDoubling") {
    expect(runBlocking { await startDoubling(8).value }, 16)
}

check(6, "doubleAll") {
    expect(runBlocking { await doubleAll([5, 1, 3]) }, [2, 6, 10])
    expect(runBlocking { await doubleAll([]) }, [])
}

check(7, "sumOfShares") {
    expect(runBlocking { try? await sumOfShares([2, 4, 5]) }, 95)
    expect(runBlocking { try? await sumOfShares([2, 0]) }, nil)
}

check(8, "countSteps") {
    expect(runBlocking { await countSteps(limit: 5) }, 5)
    let cancelled = runBlocking { () async -> Int in
        let task = Task {
            try? await Task.sleep(for: .seconds(1)) // ends early when cancelled
            return await countSteps(limit: 1000)
        }
        task.cancel()
        return await task.value
    }
    expect(cancelled, 0)
}

check(9, "finishUnlessCancelled") {
    expect(runBlocking { try? await finishUnlessCancelled() }, "done")
    let wasCancelled = runBlocking { () async -> Bool in
        let task = Task {
            try? await Task.sleep(for: .seconds(1)) // ends early when cancelled
            return try await finishUnlessCancelled()
        }
        task.cancel()
        do {
            _ = try await task.value
            return false
        } catch {
            return error is CancellationError
        }
    }
    expect(wasCancelled, true)
}

check(10, "withTimeout") {
    let quick = runBlocking {
        try? await withTimeout(.milliseconds(500)) { 7 }
    }
    expect(quick, 7)
    let slow = runBlocking { () async -> Bool in
        do {
            _ = try await withTimeout(.milliseconds(5)) {
                try await Task.sleep(for: .seconds(2))
                return 0
            }
            return false
        } catch {
            return error is TimedOut
        }
    }
    expect(slow, true)
}

check(11, "Counter") {
    let value = runBlocking { () async -> Int in
        let counter = Counter()
        await withTaskGroup(of: Void.self) { group in
            for _ in 1...100 {
                group.addTask { await counter.increment() }
            }
        }
        return await counter.value
    }
    expect(value, 100)
}

check(12, "Wallet") {
    let result = runBlocking { () async -> [Int] in
        let wallet = Wallet(balance: 10)
        let a = await wallet.spend(4)
        let b = await wallet.spend(7)
        return [a ? 1 : 0, b ? 1 : 0, await wallet.balance]
    }
    expect(result, [1, 0, 6])
}

check(13, "Loader") {
    let result = runBlocking { () async -> [String] in
        let loader = Loader()
        async let a = loader.value(for: "x")
        async let b = loader.value(for: "x")
        async let c = loader.value(for: "y")
        let values = await [a, b, c]
        return values + ["\(await loader.fetches)"]
    }
    expect(result, ["value of x", "value of x", "value of y", "2"])
}

check(14, "callerKind") {
    expect(callerKind(), "main") // checks run on the main actor
    expect(runBlocking { callerKind() }, "none")
    expect(runBlocking { await Probe().kind() }, "other")
}

check(15, "addAll") {
    let total = runBlocking { () async -> Int in
        let tally = Tally()
        await addAll([1, 2, 3], to: tally)
        await addAll([10], to: tally)
        return await tally.total
    }
    expect(total, 16)
}

check(16, "sessionGreeting") {
    expect(sessionGreeting(), "Hello, guest!")
}

check(17, "greeting") {
    expect(greeting(as: "Ada"), "Hello, Ada!")
    expect(sessionGreeting(), "Hello, guest!")
}

check(18, "triple") {
    expect(runBlocking { await triple(5) }, 15)
}

check(19, "parse") {
    expect(runBlocking { try? await parse("42") }, 42)
    let error = runBlocking { () async -> NotANumber? in
        do {
            _ = try await parse("forty")
            return nil
        } catch {
            return error as? NotANumber
        }
    }
    expect(error, NotANumber(text: "forty"))
}

check(20, "NameCounts") {
    let counts = NameCounts()
    runBlocking {
        await withTaskGroup(of: Void.self) { group in
            for n in 0..<30 {
                group.addTask { counts.record(n % 3 == 0 ? "a" : "b") }
            }
        }
    }
    expect(counts.count(of: "a"), 10)
    expect(counts.count(of: "b"), 20)
    expect(counts.count(of: "c"), 0)
}

check(21, "HitCounter") {
    let counter = HitCounter()
    runBlocking {
        await withTaskGroup(of: Void.self) { group in
            for _ in 0..<500 {
                group.addTask { counter.hit() }
            }
        }
    }
    expect(counter.total, 500)
}

check(22, "userSeenByDetachedTask") {
    expect(runBlocking { await userSeenByDetachedTask() }, "guest")
}

check(23, "squaresLimited") {
    let gauge = Gauge()
    let squares = runBlocking { await squaresLimited(Array(1...10), width: 3, gauge: gauge) }
    expect(squares, [1, 4, 9, 16, 25, 36, 49, 64, 81, 100])
    let most = runBlocking { await gauge.most }
    expect(most <= 3, "ran \(most) at once, more than 3")
    expect(most >= 2, "ran only \(most) at a time: start several at once")
}

finish()
