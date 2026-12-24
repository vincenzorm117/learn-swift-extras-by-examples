// 119: Async commands
//
// A tool that does async work conforms to AsyncParsableCommand instead, and
// its run() is `async throws`. Start it by marking the type @main, which
// calls the async main() and waits for run() to finish. Inside run(),
// everything from the concurrency section is available: here a task group
// works on several inputs at once.
//
// Run: ./run 119
// Also try: ./run 119 alpha beta gamma --delay 50

import ArgumentParser

// A plain `Fetch.main()` at the end of the file would call the synchronous
// main(), which stops with "Asynchronous root command needs availability
// annotation". @main picks the async one.
@main
struct Fetch: AsyncParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Pretend to download some pages, all at once."
    )

    @Argument var pages: [String] = ["home", "about", "contact"]
    @Option(help: "How long each download takes, in milliseconds.")
    var delay = 20

    mutating func run() async throws {
        let delay = delay // a copy, so the child tasks do not capture self
        let sizes = try await withThrowingTaskGroup(of: (String, Int).self) { group in
            for page in pages {
                group.addTask {
                    try await Task.sleep(for: .milliseconds(delay))
                    return (page, page.count * 1024) // a made-up size
                }
            }
            var sizes: [String: Int] = [:]
            for try await (page, size) in group {
                sizes[page] = size
            }
            return sizes
        }
        // The tasks finish in any order; sort for steady output.
        for (page, size) in sizes.sorted(by: { $0.key < $1.key }) {
            print("\(page): \(size) bytes")
        }
        print("total: \(sizes.values.reduce(0, +)) bytes")
    }
}

// ./run 119                     about: 5120 bytes, contact: 7168 bytes,
//                               home: 4096 bytes, total: 16384 bytes
// ./run 119 alpha beta          alpha: 5120 bytes, beta: 4096 bytes,
//                               total: 9216 bytes

// TRY IT: make a page named "missing" throw an error. What does the tool
// print, and what is its exit code (echo $? after running it)?
