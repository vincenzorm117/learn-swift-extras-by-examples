// 118: Subcommands
//
// Tools like git and swift do several jobs: `git commit`, `swift build`. Each
// job is a command of its own, listed in the parent's `subcommands`. The
// parser picks the subcommand from the first word and parses the rest with
// it. Run with no subcommand, the parent prints its help, unless it names a
// defaultSubcommand.
//
// Run: ./run 118
// Also try: ./run 118 add 2 3 4, ./run 118 stats 4 8 15, ./run 118 help add

import ArgumentParser

struct Math: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "A small calculator.",
        subcommands: [Add.self, Multiply.self, Stats.self]
    )
}

struct Add: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Add numbers.")

    @Argument var numbers: [Int] = []

    mutating func run() {
        print(numbers.reduce(0, +))
    }
}

struct Multiply: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Multiply numbers.",
        aliases: ["mul"] // ./run 118 mul 2 3 works too
    )

    @Argument var numbers: [Int] = []

    mutating func run() {
        print(numbers.reduce(1, *))
    }
}

struct Stats: ParsableCommand {
    static let configuration = CommandConfiguration(
        abstract: "Statistics about numbers.",
        subcommands: [Mean.self, Largest.self],
        defaultSubcommand: Mean.self // `stats 1 2` means `stats mean 1 2`
    )

    struct Mean: ParsableCommand {
        @Argument var numbers: [Double] = []
        mutating func run() {
            guard !numbers.isEmpty else { return print("no numbers") }
            print(numbers.reduce(0, +) / Double(numbers.count))
        }
    }

    struct Largest: ParsableCommand {
        @Argument var numbers: [Double] = []
        mutating func run() {
            print(numbers.max().map { "\($0)" } ?? "no numbers")
        }
    }
}

Math.main()

// ./run 118                    the help, listing add, multiply and stats
// ./run 118 add 2 3 4          9
// ./run 118 mul 2 3 4          24
// ./run 118 stats 4 8 15       9.0
// ./run 118 stats largest 4 8  8.0
// ./run 118 help add           the help for add alone
// ./run 118 subtract 5 2       Error: 3 unexpected arguments: 'subtract', '5', '2'

// TRY IT: add a subcommand `range` to Stats that prints the largest number
// minus the smallest.
