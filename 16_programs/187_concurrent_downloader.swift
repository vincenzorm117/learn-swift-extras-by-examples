// 187: Program: a concurrent downloader
//
// Fetches many URLs at once, a few at a time, with a progress line as each
// one finishes. It never uses the network: it writes sample files to a
// temporary folder and fetches their file:// URLs with URLSession, which
// reads local files the same way it downloads. --simulate replaces the
// fetching with pretend work of random length. Task groups (lesson 058), an
// actor (lesson 061) and an async command (lesson 119) do the work.
//
// Run: ./run 187
// Also try: ./run 187 --files 12 --max-concurrent 2, ./run 187 --simulate

import ArgumentParser
import Foundation

struct Fetched: Sendable {
    let name: String
    let bytes: Int
    let duration: Duration
}

// Keeps count of finished downloads; tasks report to it one at a time.
actor Progress {
    private let total: Int
    private var done = 0
    private var bytes = 0

    init(total: Int) { self.total = total }

    func finished(_ result: Fetched) {
        done += 1
        bytes += result.bytes
        let width = 20
        let filled = done * width / total
        let bar = String(repeating: "=", count: filled) + String(repeating: " ", count: width - filled)
        print("[\(bar)] \(done)/\(total)  \(result.name)  \(result.bytes) bytes")
    }

    var totalBytes: Int { bytes }
}

// @main starts the async main(), as in lesson 119.
@main
struct Downloader: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "fetch",
        abstract: "Fetch many files at once (local files only: no network)."
    )

    @Option(help: "How many files to fetch.")
    var files = 8

    @Option(help: "How many to fetch at the same time.")
    var maxConcurrent = 3

    @Flag(help: "Pretend to fetch, with random delays, instead of reading files.")
    var simulate = false

    func validate() throws {
        guard (1...100).contains(files) else { throw ValidationError("--files must be 1 to 100") }
        guard maxConcurrent >= 1 else { throw ValidationError("--max-concurrent must be at least 1") }
    }

    mutating func run() async throws {
        let folder = FileManager.default.temporaryDirectory
            .appending(path: "learn-swift-extras-downloads-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        // Make the "remote" files: different sizes, so they take different times.
        var urls: [URL] = []
        for number in 1...files {
            let url = folder.appending(path: "file\(number).dat")
            try Data(repeating: UInt8(number), count: number * 50_000).write(to: url)
            urls.append(url)
        }

        print("Fetching \(files) files, \(maxConcurrent) at a time\(simulate ? " (simulated)" : "")")
        let progress = Progress(total: files)
        let clock = ContinuousClock()
        let start = clock.now
        let simulate = simulate
        let maxConcurrent = maxConcurrent

        let results = try await withThrowingTaskGroup(of: Fetched.self) { group in
            var pending = urls[...]
            var results: [Fetched] = []

            // Start the first few, then one more each time one finishes, so
            // that no more than maxConcurrent run at once.
            for _ in 0..<min(maxConcurrent, pending.count) {
                let url = pending.removeFirst()
                group.addTask { try await fetch(url, simulate: simulate) }
            }
            while let result = try await group.next() {
                await progress.finished(result)
                results.append(result)
                if let url = pending.popFirst() {
                    group.addTask { try await fetch(url, simulate: simulate) }
                }
            }
            return results
        }

        let elapsed = clock.now - start
        let slowest = results.max { $0.duration < $1.duration }!
        print("Done: \(results.count) files, \(await progress.totalBytes) bytes in \(elapsed.formatted(.units(allowed: [.seconds, .milliseconds])))")
        print("Slowest: \(slowest.name)")
    }
}

func fetch(_ url: URL, simulate: Bool) async throws -> Fetched {
    let clock = ContinuousClock()
    let start = clock.now
    let bytes: Int
    if simulate {
        try await Task.sleep(for: .milliseconds(Int.random(in: 50...300)))
        bytes = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
    } else {
        let (data, _) = try await URLSession.shared.data(from: url)
        try await Task.sleep(for: .milliseconds(data.count / 5_000)) // as if over a slow line
        bytes = data.count
    }
    return Fetched(name: url.lastPathComponent, bytes: bytes, duration: clock.now - start)
}

// ./run 187 prints a line as each file arrives, in the order they finish:
// Fetching 8 files, 3 at a time
// [==                  ] 1/8  file1.dat  50000 bytes
// [=====               ] 2/8  file2.dat  100000 bytes
// ...
// Done: 8 files, 1800000 bytes in 190 ms   (the time varies)

// TRY IT: add a --fail-every N option that makes every Nth fetch throw, and
// report the failures at the end instead of stopping.
