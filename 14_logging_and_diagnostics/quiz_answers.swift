// Worked answers for quiz 14: Logging and diagnostics
//
// There is often more than one good answer. If the checks pass, yours is fine.

import Foundation
import Logging
import OSLog
import Synchronization
import struct Logging.Logger // plain `Logger` means swift-log's; os.Logger is the other

// 1. Log "started version VERSION" at info level. (Lesson 168)
func logStartup(_ logger: Logger, version: String) {
    logger.info("started version \(version)")
}

// 2. Return a copy of the logger that also writes debug lines. (Lesson 168)
func chattier(_ logger: Logger) -> Logger {
    var copy = logger
    copy.logLevel = .debug
    return copy
}

// 3. Would a logger set to `threshold` write a line at `level`? (Lesson 169)
func isWritten(_ level: Logger.Level, threshold: Logger.Level) -> Bool {
    level >= threshold
}

// 4. Log "order placed" at notice level, with metadata "order" (the id as
// text) and "items" (a list of the item names). (Lesson 169)
func logOrder(_ logger: Logger, id: Int, items: [String]) {
    logger.notice("order placed", metadata: [
        "order": "\(id)",
        "items": .array(items.map { .string($0) }),
    ])
}

// 5. Return a copy of the logger whose every line carries the metadata
// "request" set to the id. (Lesson 169)
func forRequest(_ logger: Logger, id: String) -> Logger {
    var copy = logger
    copy[metadataKey: "request"] = .string(id)
    return copy
}

// 6. Format a line like lesson 170's handler: "[LEVEL] label: message",
// followed, if there is any metadata, by " {key=value, ...}" sorted by key.
// The event's metadata wins over the handler's on a clash. (Lesson 170)
func format(_ event: LogEvent, label: String, handlerMetadata: Logger.Metadata) -> String {
    let all = handlerMetadata.merging(event.metadata ?? [:]) { _, new in new }
    let extras = all.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
    let tail = extras.isEmpty ? "" : " {" + extras.joined(separator: ", ") + "}"
    return "[\(event.level.rawValue.uppercased())] \(label): \(event.message)\(tail)"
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
        tally.counts.withLock { $0[event.level, default: 0] += 1 }
    }
}

// 8. Read this process's entries from the system log for subsystem
// "learn-swift-extras" and the given category, and return their messages in
// order. (Lesson 171)
func systemLogMessages(category: String) throws -> [String] {
    let store = try OSLogStore(scope: .currentProcessIdentifier)
    let predicate = NSPredicate(format: "subsystem == 'learn-swift-extras' AND category == %@", category)
    return try store.getEntries(matching: predicate).compactMap { ($0 as? OSLogEntryLog)?.composedMessage }
}

// 9. Log "user NAME signed in" with os.Logger at notice level, with the name
// public, and "token TOKEN" at info level with the token left private (the
// default). (Lesson 172)
func logSignIn(_ logger: os.Logger, name: String, token: String) {
    logger.notice("user \(name, privacy: .public) signed in")
    logger.info("token \(token)")
}

// 10. Return the sum of the numbers, inside an interval signpost named "sum".
// (Lesson 173)
func signpostedSum(_ numbers: [Int], signposter: OSSignposter) -> Int {
    signposter.withIntervalSignpost("sum") {
        numbers.reduce(0, +)
    }
}

// 11. Return how long the work took, by ContinuousClock. (Lesson 174)
func timed(_ work: () -> Void) -> Duration {
    ContinuousClock().measure(work)
}

// 12. Return the duration in whole milliseconds, rounded down. Use
// components. (Lesson 174)
func wholeMilliseconds(_ duration: Duration) -> Int64 {
    let (seconds, attoseconds) = duration.components
    return seconds * 1000 + attoseconds / 1_000_000_000_000_000
}

// 13. Return the average of the durations, or .zero for none. (Lesson 174)
func average(_ durations: [Duration]) -> Duration {
    guard !durations.isEmpty else { return .zero }
    return durations.reduce(.zero, +) / durations.count
}

// 14. Show a duration as minutes and seconds, such as "2:05". (Lesson 174)
func minutesAndSeconds(_ duration: Duration) -> String {
    duration.formatted(.time(pattern: .minuteSecond))
}

// 15. Return the labels of a value's stored properties, in order.
// (Lesson 175)
func propertyNames(of value: Any) -> [String] {
    Mirror(reflecting: value).children.compactMap(\.label)
}

// 16. Return how many of a value's direct children are Strings.
// (Lesson 175)
func stringCount(in value: Any) -> Int {
    Mirror(reflecting: value).children.filter { $0.value is String }.count
}

// 17. Return what dump would print for the value, as a String. dump can
// write to any TextOutputStream, and a String is one. (Lesson 175)
func dumped(_ value: Any) -> String {
    var text = ""
    dump(value, to: &text)
    return text
}

// 18. Make Card's mirror show only "holder" and "last4" (the last four
// digits of the number), so the full number never appears in a dump.
// (Lesson 175)
struct Card: CustomReflectable {
    var holder: String
    var number: String

    var customMirror: Mirror {
        Mirror(self, children: ["holder": holder, "last4": String(number.suffix(4))])
    }
}
