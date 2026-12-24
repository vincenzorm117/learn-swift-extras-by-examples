// 120: Sharing options: @OptionGroup
//
// When several commands take the same options, declare them once in a type
// that conforms to ParsableArguments, and include it with @OptionGroup. Its
// options are parsed as if they were written in the command itself. A title
// puts them under a heading of their own in --help.
//
// Run: ./run 120
// Also try: ./run 120 list --uppercase and ./run 120 count --limit 2 -v

import ArgumentParser

// Options both subcommands understand.
struct DisplayOptions: ParsableArguments {
    @Flag(name: .shortAndLong, help: "Explain what is happening.")
    var verbose = false

    @Option(help: "Use at most this many items.")
    var limit: Int?
}

struct TextOptions: ParsableArguments {
    @Flag(help: "Show the items in capitals.")
    var uppercase = false
}

let fruits = ["apple", "banana", "cherry", "damson"]

struct Fruit: ParsableCommand {
    static let configuration = CommandConfiguration(
        subcommands: [List.self, Count.self],
        defaultSubcommand: List.self
    )
}

struct List: ParsableCommand {
    @OptionGroup var display: DisplayOptions
    @OptionGroup(title: "Text") var text: TextOptions

    mutating func run() {
        let items = fruits.prefix(display.limit ?? fruits.count)
        if display.verbose { print("listing \(items.count) of \(fruits.count)") }
        for item in items {
            print(text.uppercase ? item.uppercased() : item)
        }
    }
}

struct Count: ParsableCommand {
    @OptionGroup var display: DisplayOptions

    mutating func run() {
        let count = min(display.limit ?? fruits.count, fruits.count)
        if display.verbose { print("counting with limit \(display.limit ?? 0)") }
        print(count)
    }
}

Fruit.main()

// ./run 120                       apple banana cherry damson, one per line
// ./run 120 list --uppercase      APPLE BANANA CHERRY DAMSON
// ./run 120 list --limit 2 -v     listing 2 of 4, apple, banana
// ./run 120 count --limit 2 -v    counting with limit 2, then 2
// ./run 120 list --help           the options, with --uppercase under TEXT:
// ./run 120 count --uppercase     Error: Unknown option '--uppercase'

// TRY IT: add a --reverse flag to DisplayOptions and use it in both commands.
