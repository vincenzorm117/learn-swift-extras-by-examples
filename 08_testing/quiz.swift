// Quiz 8: Testing (lessons 099-110)
//
// Replace each todo() with your own code, then run: ./quiz 8
// Check just one challenge, such as number 3: ./quiz 8 3
// Worked answers: quiz_answers.swift, next to this file
//
// This quiz is an ordinary program, not a test target: the challenges are
// about writing code that is easy to test, and the fakes that tests use.

import Foundation
import QuizSupport // todo(), check() and expect()
import Synchronization

// 1. Code that prints is hard to check; code that returns is easy. Return
// the line that would be printed: "Order 42: 3 items" (or "1 item").
// (Lesson 099)
func orderLine(number: Int, items: Int) -> String {
    todo()
}

// 2. Like a parameterized test: run the check on every input and return the
// inputs for which it gave false, in order. (Lesson 102)
func failingInputs(_ inputs: [Int], _ check: (Int) -> Bool) -> [Int] {
    todo()
}

enum ParseError: Error, Equatable {
    case empty
    case notANumber(String)
}

func parse(_ text: String) throws(ParseError) -> Int {
    guard !text.isEmpty else { throw .empty }
    guard let n = Int(text) else { throw .notANumber(text) }
    return n
}

// 3. Like #expect(throws:): return true if the closure throws a ParseError,
// false if it throws something else or nothing. (Lesson 103)
func throwsParseError(_ body: () throws -> Void) -> Bool {
    todo()
}

// 4. Return the ParseError that parse throws for this text, or nil if it
// does not throw. (Lesson 103)
func parseError(for text: String) -> ParseError? {
    todo()
}

// 5. Make reading a file testable: instead of opening a real file, take the
// "read" step as a closure. Count the lines that read gives for the name,
// ignoring empty lines; return nil if read throws. (Lesson 108)
func countLines(in name: String, read: (String) throws -> String) -> Int? {
    todo()
}

protocol HourSource {
    var hour: Int { get } // 0 to 23
}

// 6. A fake for tests: it always gives the hour it was made with.
// (Lesson 108)
struct FixedHour: HourSource {
    let fixed: Int

    var hour: Int {
        todo()
    }
}

// 7. The code under test: "Good morning" before 12, "Good afternoon" before
// 18, otherwise "Good evening". It asks the clock it is given. (Lesson 108)
func greeting(_ clock: some HourSource) -> String {
    todo()
}

protocol Logger {
    func log(_ message: String)
}

// 8. A spy: it remembers every message instead of printing it. (Lesson 108)
final class SpyLogger: Logger {
    private(set) var messages: [String] = []

    func log(_ message: String) {
        todo()
    }
}

protocol PaymentGateway {
    func charge(cents: Int) throws -> String // returns a receipt id
}

struct PaymentDeclined: Error {}

// 9. Charge the gateway and return "paid: RECEIPT". If it throws, log
// "payment failed for CENTS" and return "declined". With no charge at all
// (0 cents or less), return "nothing to pay" without calling the gateway.
// (Lesson 108)
func checkout(cents: Int, gateway: any PaymentGateway, logger: any Logger) -> String {
    todo()
}

// 10. Like a confirmation: call `body`, giving it a callback, and return how
// many times the body called that callback. (Lesson 109)
func timesCalled(_ body: (() -> Void) -> Void) -> Int {
    todo()
}

// 11. A random number generator for tests that returns the given values in
// order, starting again from the first when it runs out. (Lessons 108 and
// 144)
struct ScriptedRandom: RandomNumberGenerator {
    let values: [UInt64]
    var position = 0

    mutating func next() -> UInt64 {
        todo()
    }
}

// 12. Setup and teardown in one: make a new empty folder inside the
// temporary directory, call body with it, then remove the folder, even if
// body throws. Return what body returns. (Lesson 107)
func withTemporaryFolder<T>(_ body: (URL) throws -> T) throws -> T {
    todo()
}

// 13. Like withKnownIssue: given each test's result (true for passed) and
// the names of tests with known issues, return the tests that failed and are
// not known (sorted), and the known ones that now pass (sorted). (Lesson 106)
func review(_ results: [String: Bool], known: Set<String>) -> (unexpected: [String], fixed: [String]) {
    todo()
}

protocol WeatherService: Sendable {
    func temperature(in city: String) async throws -> Double
}

struct UnknownCity: Error {}

// 14. A fake weather service: it answers from its dictionary, and throws
// UnknownCity for any city not in it. (Lessons 104 and 108)
struct FakeWeather: WeatherService {
    let temperatures: [String: Double]

    func temperature(in city: String) async throws -> Double {
        todo()
    }
}

// 15. Return the warmest of the cities, asking the service for each. Skip
// cities it cannot answer for; return nil if it answers for none.
// (Lesson 104)
func warmest(_ cities: [String], service: some WeatherService) async -> String? {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "orderLine") {
    expect(orderLine(number: 42, items: 3), "Order 42: 3 items")
    expect(orderLine(number: 7, items: 1), "Order 7: 1 item")
}

check(2, "failingInputs") {
    expect(failingInputs([1, 2, 3, 4, 5]) { $0 % 2 == 1 }, [2, 4])
    expect(failingInputs([]) { _ in false }, [])
}

check(3, "throwsParseError") {
    expect(throwsParseError { _ = try parse("") }, true)
    expect(throwsParseError { _ = try parse("12") }, false)
    expect(throwsParseError { throw CocoaError(.fileNoSuchFile) }, false)
}

check(4, "parseError") {
    expect(parseError(for: ""), .empty)
    expect(parseError(for: "x1"), .notANumber("x1"))
    expect(parseError(for: "5"), nil)
}

check(5, "countLines") {
    let files = ["notes": "one\n\ntwo\nthree\n", "empty": ""]
    let read: (String) throws -> String = { name in
        guard let text = files[name] else { throw CocoaError(.fileNoSuchFile) }
        return text
    }
    expect(countLines(in: "notes", read: read), 3)
    expect(countLines(in: "empty", read: read), 0)
    expect(countLines(in: "missing", read: read), nil)
}

check(6, "FixedHour") {
    expect(FixedHour(fixed: 9).hour, 9)
    expect(FixedHour(fixed: 23).hour, 23)
}

check(7, "greeting") {
    expect(greeting(FixedHour(fixed: 8)), "Good morning")
    expect(greeting(FixedHour(fixed: 12)), "Good afternoon")
    expect(greeting(FixedHour(fixed: 17)), "Good afternoon")
    expect(greeting(FixedHour(fixed: 18)), "Good evening")
    expect(greeting(FixedHour(fixed: 0)), "Good morning")
}

check(8, "SpyLogger") {
    let spy = SpyLogger()
    spy.log("a")
    spy.log("b")
    expect(spy.messages, ["a", "b"])
}

check(9, "checkout") {
    let spy = SpyLogger()
    expect(checkout(cents: 500, gateway: FakeGateway(declines: false), logger: spy), "paid: R500")
    expect(spy.messages, [])
    expect(checkout(cents: 250, gateway: FakeGateway(declines: true), logger: spy), "declined")
    expect(spy.messages, ["payment failed for 250"])
    expect(checkout(cents: 0, gateway: ExplodingGateway(), logger: spy), "nothing to pay")
}

check(10, "timesCalled") {
    expect(timesCalled { done in done(); done(); done() }, 3)
    expect(timesCalled { _ in }, 0)
}

check(11, "ScriptedRandom") {
    var rng = ScriptedRandom(values: [5, 7])
    expect([rng.next(), rng.next(), rng.next()], [5, 7, 5])
    // The same script gives the same dice rolls every time.
    let script: [UInt64] = [0x9E37_79B9_7F4A_7C15, 0x1234_5678_9ABC_DEF0, 42 << 40]
    var first = ScriptedRandom(values: script)
    var second = ScriptedRandom(values: script)
    let a = (0..<6).map { _ in Int.random(in: 1...6, using: &first) }
    let b = (0..<6).map { _ in Int.random(in: 1...6, using: &second) }
    expect(a, b)
}

check(12, "withTemporaryFolder") {
    var seen: URL?
    let result = try? withTemporaryFolder { folder in
        seen = folder
        try "hi".write(to: folder.appending(path: "a.txt"), atomically: true, encoding: .utf8)
        return try FileManager.default.contentsOfDirectory(atPath: folder.path)
    }
    expect(result, ["a.txt"])
    expect(seen.map { $0.path.hasPrefix(FileManager.default.temporaryDirectory.path) } == true,
           "the folder is inside the temporary directory")
    expect(seen.map { !FileManager.default.fileExists(atPath: $0.path) } == true,
           "the folder is removed afterwards")
    var failed: URL?
    _ = try? withTemporaryFolder { folder -> Int in
        failed = folder
        throw CocoaError(.fileWriteUnknown)
    }
    expect(failed.map { !FileManager.default.fileExists(atPath: $0.path) } == true,
           "the folder is removed even when body throws")
}

check(13, "review") {
    let results = ["a": true, "b": false, "c": false, "d": true, "e": false]
    let (unexpected, fixed) = review(results, known: ["c", "d"])
    expect(unexpected, ["b", "e"])
    expect(fixed, ["d"])
}

check(14, "FakeWeather") {
    let fake = FakeWeather(temperatures: ["Oslo": 3])
    expect(runBlocking { try? await fake.temperature(in: "Oslo") }, 3)
    expect(runBlocking { try? await fake.temperature(in: "Atlantis") }, nil)
}

check(15, "warmest") {
    let fake = FakeWeather(temperatures: ["Oslo": 3, "Rome": 21, "Cairo": 30])
    expect(runBlocking { await warmest(["Oslo", "Rome", "Cairo"], service: fake) }, "Cairo")
    expect(runBlocking { await warmest(["Oslo", "Atlantis"], service: fake) }, "Oslo")
    expect(runBlocking { await warmest(["Atlantis"], service: fake) }, nil)
}

finish()

// Helpers for the checks above. Swift finds declarations anywhere in the
// file, so they can come after the code that uses them.

// Runs async code from a check, which is synchronous, and waits for it.
final class ResultBox<T: Sendable>: Sendable {
    let value = Mutex<T?>(nil)
}

func runBlocking<T: Sendable>(_ operation: @escaping @Sendable () async -> T) -> T {
    let box = ResultBox<T>()
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        let result = await operation()
        box.value.withLock { $0 = result }
        done.signal()
    }
    done.wait()
    return box.value.withLock { $0! }
}

struct FakeGateway: PaymentGateway {
    let declines: Bool
    func charge(cents: Int) throws -> String {
        if declines { throw PaymentDeclined() }
        return "R\(cents)"
    }
}

struct ExplodingGateway: PaymentGateway {
    func charge(cents: Int) throws -> String {
        fatalError("the gateway should not be called")
    }
}
