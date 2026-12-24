// Quiz 14: Logging and diagnostics (lessons 168-175)
//
// Replace each todo() with your own code, then run: ./quiz 14
// Check just one challenge, such as number 3: ./quiz 14 3
// Worked answers: quiz_answers.swift, next to this file

import QuizSupport // todo(), check() and expect()
import Foundation
import Logging
import OSLog
import Synchronization
import struct Logging.Logger // plain `Logger` means swift-log's; os.Logger is the other

// 1. Log "started version VERSION" at info level. (Lesson 168)
func logStartup(_ logger: Logger, version: String) {
    todo()
}

// 2. Return a copy of the logger that also writes debug lines. (Lesson 168)
func chattier(_ logger: Logger) -> Logger {
    todo()
}

// 3. Would a logger set to `threshold` write a line at `level`? (Lesson 169)
func isWritten(_ level: Logger.Level, threshold: Logger.Level) -> Bool {
    todo()
}

// 4. Log "order placed" at notice level, with metadata "order" (the id as
// text) and "items" (a list of the item names). (Lesson 169)
func logOrder(_ logger: Logger, id: Int, items: [String]) {
    todo()
}

// 5. Return a copy of the logger whose every line carries the metadata
// "request" set to the id. (Lesson 169)
func forRequest(_ logger: Logger, id: String) -> Logger {
    todo()
}

// 6. Format a line like lesson 170's handler: "[LEVEL] label: message",
// followed, if there is any metadata, by " {key=value, ...}" sorted by key.
// The event's metadata wins over the handler's on a clash. (Lesson 170)
func format(_ event: LogEvent, label: String, handlerMetadata: Logger.Metadata) -> String {
    todo()
}

// 7. Finish this handler's log(event:): it counts the lines at each level in `counts`,
// which is shared by all its copies. (Lesson 170)
final class LevelCounts: Sendable {
    let counts = Mutex<[Logger.Level: Int]>([:])
}

struct CountingHandler: LogHandler {
    let tally: LevelCounts
    var logLevel: Logger.Level = .trace
    var metadata: Logger.Metadata = [:]

    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { metadata[key] }
        set { metadata[key] = newValue }
    }

    func log(event: LogEvent) {
        todo()
    }
}

// 8. Read this process's entries from the system log for subsystem
// "learn-swift-extras" and the given category, and return their messages in
// order. (Lesson 171)
func systemLogMessages(category: String) throws -> [String] {
    todo()
}

// 9. Log "user NAME signed in" with os.Logger at notice level, with the name
// public, and "token TOKEN" at info level with the token left private (the
// default). (Lesson 172)
func logSignIn(_ logger: os.Logger, name: String, token: String) {
    todo()
}

// 10. Return the sum of the numbers, inside an interval signpost named "sum".
// (Lesson 173)
func signpostedSum(_ numbers: [Int], signposter: OSSignposter) -> Int {
    todo()
}

// 11. Return how long the work took, by ContinuousClock. (Lesson 174)
func timed(_ work: () -> Void) -> Duration {
    todo()
}

// 12. Return the duration in whole milliseconds, rounded down. Use
// components. (Lesson 174)
func wholeMilliseconds(_ duration: Duration) -> Int64 {
    todo()
}

// 13. Return the average of the durations, or .zero for none. (Lesson 174)
func average(_ durations: [Duration]) -> Duration {
    todo()
}

// 14. Show a duration as minutes and seconds, such as "2:05". (Lesson 174)
func minutesAndSeconds(_ duration: Duration) -> String {
    todo()
}

// 15. Return the labels of a value's stored properties, in order.
// (Lesson 175)
func propertyNames(of value: Any) -> [String] {
    todo()
}

// 16. Return how many of a value's direct children are Strings.
// (Lesson 175)
func stringCount(in value: Any) -> Int {
    todo()
}

// 17. Return what dump would print for the value, as a String. dump can
// write to any TextOutputStream, and a String is one. (Lesson 175)
func dumped(_ value: Any) -> String {
    todo()
}

// 18. Make Card's mirror show only "holder" and "last4" (the last four
// digits of the number), so the full number never appears in a dump.
// (Lesson 175)
struct Card: CustomReflectable {
    var holder: String
    var number: String

    var customMirror: Mirror {
        todo()
    }
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "logStartup") {
    let (logger, record) = recordingLogger()
    logStartup(logger, version: "1.2")
    expect(record.lines, ["info started version 1.2"])
}

check(2, "chattier") {
    var (logger, record) = recordingLogger()
    logger.logLevel = .info
    let loud = chattier(logger)
    loud.debug("one")
    logger.debug("two")
    expect(record.lines, ["debug one"])
    expect(logger.logLevel, .info)
}

check(3, "isWritten") {
    expect(isWritten(.error, threshold: .warning), true)
    expect(isWritten(.info, threshold: .info), true)
    expect(isWritten(.debug, threshold: .info), false)
}

check(4, "logOrder") {
    let (logger, record) = recordingLogger()
    logOrder(logger, id: 7, items: ["tea", "cups"])
    expect(record.lines, [#"notice order placed items=["tea", "cups"] order=7"#])
}

check(5, "forRequest") {
    let (logger, record) = recordingLogger()
    let tagged = forRequest(logger, id: "r-1")
    tagged.info("a")
    logger.info("b")
    expect(record.lines, ["info a request=r-1", "info b"])
}

check(6, "format") {
    let event = LogEvent(level: .warning, message: "disk", metadata: ["free": "2GB", "user": "eve"],
                         source: nil, file: "", function: "", line: 0)
    expect(format(event, label: "app", handlerMetadata: ["user": "ada"]),
           "[WARNING] app: disk {free=2GB, user=eve}")
    let plain = LogEvent(level: .info, message: "started", metadata: nil,
                         source: nil, file: "", function: "", line: 0)
    expect(format(plain, label: "app", handlerMetadata: [:]), "[INFO] app: started")
}

check(7, "CountingHandler") {
    let tally = LevelCounts()
    let logger = Logger(label: "count") { _ in CountingHandler(tally: tally) }
    logger.info("a")
    logger.info("b")
    logger.error("c")
    expect(tally.counts.withLock { $0 }, [.info: 2, .error: 1])
}

check(8, "systemLogMessages") {
    let logger = os.Logger(subsystem: "learn-swift-extras", category: "quiz8")
    logger.notice("first")
    logger.error("second")
    os.Logger(subsystem: "learn-swift-extras", category: "other").notice("not this one")
    expect((try? systemLogMessages(category: "quiz8")) ?? [], ["first", "second"])
}

check(9, "logSignIn") {
    logSignIn(os.Logger(subsystem: "learn-swift-extras", category: "quiz9"), name: "ada", token: "xyz")
    expect(storedMessages(category: "quiz9"), ["user ada signed in", "token <private>"])
}

check(10, "signpostedSum") {
    let signposter = OSSignposter(subsystem: "learn-swift-extras", category: .pointsOfInterest)
    expect(signpostedSum([1, 2, 3], signposter: signposter), 6)
}

check(11, "timed") {
    let duration = timed { Thread.sleep(forTimeInterval: 0.02) }
    expect(duration >= .milliseconds(20) && duration < .seconds(2), "expected about 20 ms, got \(duration)")
}

check(12, "wholeMilliseconds") {
    expect(wholeMilliseconds(.seconds(2)), 2000)
    expect(wholeMilliseconds(.microseconds(1999)), 1)
    expect(wholeMilliseconds(.milliseconds(1500)), 1500)
}

check(13, "average") {
    expect(average([.seconds(1), .seconds(2)]), .milliseconds(1500))
    expect(average([]), .zero)
}

check(14, "minutesAndSeconds") {
    expect(minutesAndSeconds(.seconds(125)), "2:05")
    expect(minutesAndSeconds(.seconds(59)), "0:59")
}

struct Point3 {
    var x = 1, y = 2, z = 3
}

check(15, "propertyNames") {
    expect(propertyNames(of: Point3()), ["x", "y", "z"])
    expect(propertyNames(of: (name: "Ada", age: 36)), ["name", "age"])
}

check(16, "stringCount") {
    struct Mixed { var a = "a"; var b = 2; var c = "c"; var d = [1] }
    expect(stringCount(in: Mixed()), 2)
    expect(stringCount(in: Point3()), 0)
}

check(17, "dumped") {
    expect(dumped([1, 2]), "▿ 2 elements\n  - 1\n  - 2\n")
}

check(18, "Card") {
    let card = Card(holder: "Ada", number: "4111111111111111")
    expect(propertyNames(of: card), ["holder", "last4"])
    expect(Mirror(reflecting: card).descendant("last4") as? String, "1111")
    expect(!dumped(card).contains("4111111111111111"), "the full number should not appear")
}

// Helpers for the checks: a swift-log handler that records each line as
// "level message key=value ...", and a reader for the system log.
final class Record: Sendable {
    let storage = Mutex<[String]>([])
    var lines: [String] { storage.withLock { $0 } }
}

struct RecordingHandler: LogHandler {
    let record: Record
    var logLevel: Logger.Level = .trace
    var metadata: Logger.Metadata = [:]
    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { metadata[key] }
        set { metadata[key] = newValue }
    }
    func log(event: LogEvent) {
        let all = metadata.merging(event.metadata ?? [:]) { _, new in new }
        let extras = all.sorted { $0.key < $1.key }.map { " \($0.key)=\($0.value)" }.joined()
        record.storage.withLock { $0.append("\(event.level) \(event.message)\(extras)") }
    }
}

func recordingLogger() -> (Logger, Record) {
    let record = Record()
    return (Logger(label: "quiz") { _ in RecordingHandler(record: record) }, record)
}

func storedMessages(category: String) -> [String] {
    guard let store = try? OSLogStore(scope: .currentProcessIdentifier),
          let entries = try? store.getEntries(matching: NSPredicate(format: "category == %@", category))
    else { return [] }
    return entries.compactMap { ($0 as? OSLogEntryLog)?.composedMessage }
}

finish()
