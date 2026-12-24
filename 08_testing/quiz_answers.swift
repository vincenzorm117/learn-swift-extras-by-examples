// Worked answers for quiz 8: Testing
//
// There is often more than one good answer. If the checks pass, yours is fine.

import Foundation
import Synchronization

// 1. Code that prints is hard to check; code that returns is easy. Return
// the line that would be printed: "Order 42: 3 items" (or "1 item").
// (Lesson 099)
func orderLine(number: Int, items: Int) -> String {
    "Order \(number): \(items) item\(items == 1 ? "" : "s")"
}

// 2. Like a parameterized test: run the check on every input and return the
// inputs for which it gave false, in order. (Lesson 102)
func failingInputs(_ inputs: [Int], _ check: (Int) -> Bool) -> [Int] {
    inputs.filter { !check($0) }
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
    do {
        try body()
        return false
    } catch is ParseError {
        return true
    } catch {
        return false
    }
}

// 4. Return the ParseError that parse throws for this text, or nil if it
// does not throw. (Lesson 103)
func parseError(for text: String) -> ParseError? {
    do {
        _ = try parse(text)
        return nil
    } catch {
        return error // typed throws: error is already a ParseError
    }
}

// 5. Make reading a file testable: instead of opening a real file, take the
// "read" step as a closure. Count the lines that read gives for the name,
// ignoring empty lines; return nil if read throws. (Lesson 108)
func countLines(in name: String, read: (String) throws -> String) -> Int? {
    guard let text = try? read(name) else { return nil }
    return text.split(separator: "\n").count // split drops the empty lines
}

protocol HourSource {
    var hour: Int { get } // 0 to 23
}

// 6. A fake for tests: it always gives the hour it was made with.
// (Lesson 108)
struct FixedHour: HourSource {
    let fixed: Int

    var hour: Int {
        fixed
    }
}

// 7. The code under test: "Good morning" before 12, "Good afternoon" before
// 18, otherwise "Good evening". It asks the clock it is given. (Lesson 108)
func greeting(_ clock: some HourSource) -> String {
    switch clock.hour {
    case ..<12: "Good morning"
    case ..<18: "Good afternoon"
    default: "Good evening"
    }
}

protocol Logger {
    func log(_ message: String)
}

// 8. A spy: it remembers every message instead of printing it. (Lesson 108)
final class SpyLogger: Logger {
    private(set) var messages: [String] = []

    func log(_ message: String) {
        messages.append(message)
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
    guard cents > 0 else { return "nothing to pay" }
    do {
        let receipt = try gateway.charge(cents: cents)
        return "paid: \(receipt)"
    } catch {
        logger.log("payment failed for \(cents)")
        return "declined"
    }
}

// 10. Like a confirmation: call `body`, giving it a callback, and return how
// many times the body called that callback. (Lesson 109)
func timesCalled(_ body: (() -> Void) -> Void) -> Int {
    var count = 0
    body { count += 1 }
    return count
}

// 11. A random number generator for tests that returns the given values in
// order, starting again from the first when it runs out. (Lessons 108 and
// 144)
struct ScriptedRandom: RandomNumberGenerator {
    let values: [UInt64]
    var position = 0

    mutating func next() -> UInt64 {
        let value = values[position % values.count]
        position += 1
        return value
    }
}

// 12. Setup and teardown in one: make a new empty folder inside the
// temporary directory, call body with it, then remove the folder, even if
// body throws. Return what body returns. (Lesson 107)
func withTemporaryFolder<T>(_ body: (URL) throws -> T) throws -> T {
    let folder = FileManager.default.temporaryDirectory
        .appending(path: "quiz8-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: folder) } // runs however we leave
    return try body(folder)
}

// 13. Like withKnownIssue: given each test's result (true for passed) and
// the names of tests with known issues, return the tests that failed and are
// not known (sorted), and the known ones that now pass (sorted). (Lesson 106)
func review(_ results: [String: Bool], known: Set<String>) -> (unexpected: [String], fixed: [String]) {
    let unexpected = results.filter { !$0.value && !known.contains($0.key) }.map(\.key)
    let fixed = results.filter { $0.value && known.contains($0.key) }.map(\.key)
    return (unexpected.sorted(), fixed.sorted())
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
        guard let value = temperatures[city] else { throw UnknownCity() }
        return value
    }
}

// 15. Return the warmest of the cities, asking the service for each. Skip
// cities it cannot answer for; return nil if it answers for none.
// (Lesson 104)
func warmest(_ cities: [String], service: some WeatherService) async -> String? {
    var best: (city: String, temperature: Double)?
    for city in cities {
        guard let t = try? await service.temperature(in: city) else { continue }
        if best == nil || t > best!.temperature {
            best = (city, t)
        }
    }
    return best?.city
}
