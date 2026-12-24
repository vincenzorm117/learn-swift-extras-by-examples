// 189: Program: a log analyzer
//
// Reads a web server's log and reports what happened: lines per level, the
// busiest paths, the slowest requests, response-time percentiles, requests
// per minute, and the errors. It reads a file, or a built-in sample. Each
// line is parsed with a Regex (lesson 021); the counting uses dictionaries,
// an OrderedDictionary (lesson 124) and Algorithms' max(count:) (lesson 137).
//
// Run: ./run 189
// Also try: ./run 189 --top 2, ./run 189 --level error, ./run 189 some.log

import Algorithms
import ArgumentParser
import Collections
import Foundation

let sampleLog = """
    2026-12-24T10:00:01Z INFO  http GET /index.html 200 12ms
    2026-12-24T10:00:02Z INFO  http GET /about.html 200 8ms
    2026-12-24T10:00:05Z INFO  http GET /index.html 200 15ms
    2026-12-24T10:00:09Z WARN  db   slow query on orders
    2026-12-24T10:00:12Z INFO  http POST /api/orders 201 240ms
    2026-12-24T10:00:30Z ERROR http GET /api/orders/77 500 31ms
    2026-12-24T10:01:02Z INFO  http GET /index.html 200 11ms
    2026-12-24T10:01:04Z INFO  http GET /missing 404 3ms
    2026-12-24T10:01:10Z ERROR db   connection reset by peer
    2026-12-24T10:01:15Z INFO  http GET /api/orders 200 95ms
    2026-12-24T10:01:40Z INFO  http GET /index.html 200 9ms
    2026-12-24T10:02:03Z WARN  http GET /api/report 200 1830ms
    2026-12-24T10:02:20Z INFO  http GET /about.html 200 7ms
    this line is not in the expected format
    2026-12-24T10:02:41Z ERROR http POST /api/orders 503 12ms
    """

struct Entry {
    let minute: String  // "10:01"
    let level: String
    let component: String
    let message: String
    var request: Request?
}

struct Request {
    let method: String
    let path: String
    let status: Int
    let milliseconds: Int
}

func parseLine(_ line: Substring) -> Entry? {
    // "2026-12-24T10:00:01Z INFO  http GET /index.html 200 12ms"
    let linePattern = /^\d{4}-\d{2}-\d{2}T(?<minute>\d{2}:\d{2}):\d{2}Z\s+(?<level>[A-Z]+)\s+(?<component>\S+)\s+(?<message>.*)$/
    let requestPattern = /^(?<method>[A-Z]+) (?<path>\S+) (?<status>\d{3}) (?<ms>\d+)ms$/
    guard let match = line.wholeMatch(of: linePattern) else { return nil }
    var entry = Entry(minute: String(match.minute), level: String(match.level),
                      component: String(match.component), message: String(match.message))
    if let request = match.message.wholeMatch(of: requestPattern) {
        entry.request = Request(method: String(request.method), path: String(request.path),
                                status: Int(request.status)!, milliseconds: Int(request.ms)!)
    }
    return entry
}

// The value below which the given fraction of the sorted values fall.
func percentile(_ fraction: Double, of sorted: [Int]) -> Int {
    let rank = Int((fraction * Double(sorted.count)).rounded(.up)) - 1
    return sorted[min(max(rank, 0), sorted.count - 1)]
}

struct LogAnalyzer: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "logstats",
        abstract: "Summarize a web server log."
    )

    @Argument(help: "The log file. Without it, a sample log is used.")
    var file: String?

    @Option(name: .shortAndLong, help: "How many paths and slow requests to list.")
    var top = 3

    @Option(help: "Only look at lines of this level, such as error.")
    var level: String?

    mutating func run() throws {
        let text: String
        if let file {
            guard let contents = try? String(contentsOfFile: file, encoding: .utf8) else {
                throw ValidationError("cannot read \(file)")
            }
            text = contents
        } else {
            text = sampleLog
        }

        let lines = text.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces)[...] }
        var entries = lines.compactMap(parseLine)
        let skipped = lines.count - entries.count
        if let level {
            entries = entries.filter { $0.level == level.uppercased() }
        }
        print("\(entries.count) entries\(skipped == 0 ? "" : skipped == 1 ? ", 1 line not understood" : ", \(skipped) lines not understood")")
        guard !entries.isEmpty else { return }

        section("By level")
        let levels = Dictionary(grouping: entries, by: \.level).mapValues(\.count)
        for name in ["INFO", "WARN", "ERROR"] where levels[name] != nil {
            print("  \(name.padding(toLength: 6, withPad: " ", startingAt: 0)) \(levels[name]!)")
        }

        let requests = entries.compactMap(\.request)
        if !requests.isEmpty {
            section("Busiest paths")
            let byPath = Dictionary(grouping: requests, by: \.path).mapValues(\.count)
            let busiest = byPath.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
            for (path, count) in busiest.prefix(top) {
                print("  \(count)  \(path)")
            }

            section("Slowest requests")
            for request in requests.max(count: top, sortedBy: { $0.milliseconds < $1.milliseconds }).reversed() {
                print("  \(request.milliseconds) ms  \(request.method) \(request.path)")
            }

            section("Response times")
            let times = requests.map(\.milliseconds).sorted()
            print("  median \(percentile(0.5, of: times)) ms, 95th percentile \(percentile(0.95, of: times)) ms")

            let failures = requests.filter { $0.status >= 500 }.count
            let rate = Double(failures) / Double(requests.count)
            print("  \(failures) of \(requests.count) requests failed (\(rate.formatted(.percent.precision(.fractionLength(0)))))")
        }

        section("Requests per minute")
        var perMinute: OrderedDictionary<String, Int> = [:] // keeps the log's order
        for entry in entries where entry.request != nil {
            perMinute[entry.minute, default: 0] += 1
        }
        for (minute, count) in perMinute {
            print("  \(minute)  \(String(repeating: "*", count: count))")
        }

        let errors = entries.filter { $0.level == "ERROR" }
        if !errors.isEmpty {
            section("Errors")
            for error in errors {
                print("  \(error.minute) [\(error.component)] \(error.message)")
            }
        }
    }

    func section(_ title: String) {
        print("\n\(title)")
    }
}

LogAnalyzer.main()

// ./run 189 prints, among the rest:
// 14 entries, 1 line not understood
// ...
// Slowest requests
//   1830 ms  GET /api/report
//   240 ms  POST /api/orders
//   95 ms  GET /api/orders

// TRY IT: add a --since option, such as 10:01, that skips earlier entries.
