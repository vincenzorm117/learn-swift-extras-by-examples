// 117: Help text
//
// Good help is most of what makes a tool pleasant to use. CommandConfiguration
// sets the command's name, a one-line abstract, a longer discussion and a
// version for --version. Each argument, option and flag takes `help:`, and
// ArgumentHelp can also rename the value in the usage line or hide an option.
// This tool prints its help when it is run with nothing to do.
//
// Run: ./run 117
// Also try: ./run 117 notes.txt todo.txt and ./run 117 --version

import ArgumentParser

struct WordCount: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "wc-lite",
        abstract: "Count the words in some files.",
        discussion: """
            Counts are made by splitting on spaces and new lines, so \
            "don't" is one word and "e-mail" is one word too.
            """,
        version: "1.0.0"
    )

    @Argument(help: "The files to count.")
    var files: [String] = []

    @Option(name: .shortAndLong,
            help: ArgumentHelp("Show only the largest N files.", valueName: "n"))
    var top: Int?

    @Flag(help: "Print the total at the end.")
    var total = false

    @Flag(help: .hidden) // works, but is not listed in --help
    var debug = false

    mutating func run() {
        guard !files.isEmpty else {
            print(Self.helpMessage())
            return
        }
        // Pretend counts, so that the lesson needs no real files.
        let counts = files.map { (name: $0, words: $0.count * 100) }
        let shown = counts.sorted { $0.words > $1.words }.prefix(top ?? counts.count)
        for file in shown {
            print("\(file.words)\t\(file.name)")
        }
        if total { print("\(counts.map(\.words).reduce(0, +))\ttotal") }
        if debug { print("(debug: \(files.count) files)") }
    }
}

WordCount.main()

// ./run 117 prints the help:
// OVERVIEW: Count the words in some files.
//
// Counts are made by splitting on spaces and new lines, so "don't" is one word
// and "e-mail" is one word too.
//
// USAGE: wc-lite [<files> ...] [--top <n>] [--total]
//
// ARGUMENTS:
//   <files>                 The files to count.
//
// OPTIONS:
//   -t, --top <n>           Show only the largest N files.
//   --total                 Print the total at the end.
//   --version               Show the version.
//   -h, --help              Show help information.
//
// ./run 117 a.txt notes.txt --total    900 notes.txt, 500 a.txt, 1400 total
// ./run 117 --version                  1.0.0

// TRY IT: add an --exclude option that takes several file names, with help
// text, and check how --help shows it.
