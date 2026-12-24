// 188: Program: a todo list
//
// A to-do list with subcommands: add, list, done, remove and clear. The items
// are kept as JSON in a file in the temporary directory, named for the
// course, so they last between runs until the system clears it (--file
// chooses another place). With no subcommand it lists the items. It uses
// ArgumentParser subcommands (lesson 118), Codable (lesson 027) and dates
// (lesson 014).
//
// Run: ./run 188
// Also try: ./run 188 add "buy milk" --priority high, ./run 188 done 1,
// ./run 188 list --all, ./run 188 remove 1, ./run 188 clear, ./run 188 help

import ArgumentParser
import Foundation

struct Item: Codable {
    var title: String
    var priority: Priority
    var created: Date
    var done = false
}

enum Priority: String, Codable, ExpressibleByArgument, CaseIterable, Comparable {
    case low, normal, high

    static func < (a: Priority, b: Priority) -> Bool {
        allCases.firstIndex(of: a)! < allCases.firstIndex(of: b)!
    }
}

// Where the list lives, and how it is read and written.
struct Store: ParsableArguments {
    @Option(help: "The JSON file to keep the list in.")
    var file = FileManager.default.temporaryDirectory
        .appending(path: "learn-swift-extras-todo.json").path()

    func load() throws -> [Item] {
        guard let data = FileManager.default.contents(atPath: file) else { return [] } // no file yet
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([Item].self, from: data)
    }

    func save(_ items: [Item]) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(items).write(to: URL(filePath: file), options: .atomic)
    }

    // Item numbers start at 1, as people count.
    func index(of number: Int, in items: [Item]) throws -> Int {
        guard items.indices.contains(number - 1) else {
            throw ValidationError("there is no item \(number); `list --all` shows the numbers")
        }
        return number - 1
    }
}

struct Todo: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "todo",
        abstract: "A small to-do list.",
        subcommands: [Add.self, List.self, Done.self, Remove.self, Clear.self],
        defaultSubcommand: List.self
    )
}

struct Add: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Add an item.")

    @OptionGroup var store: Store
    @Argument(help: "What to do. Several words are joined together.") var words: [String]
    @Option(name: .shortAndLong, help: "low, normal or high.") var priority: Priority = .normal

    func run() throws {
        var items = try store.load()
        items.append(Item(title: words.joined(separator: " "), priority: priority, created: .now))
        try store.save(items)
        print("added \(items.count): \(items.last!.title)")
    }
}

struct List: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "List the items not yet done.")

    @OptionGroup var store: Store
    @Flag(help: "Show finished items too.") var all = false

    func run() throws {
        let items = try store.load()
        let shown = items.enumerated().filter { all || !$0.element.done }
        guard !shown.isEmpty else {
            print(items.isEmpty ? "Nothing to do. Add something: ./run 188 add \"water the plants\""
                                : "All done! (`list --all` shows finished items)")
            return
        }
        // Highest priority first; otherwise in the order they were added.
        let sorted = shown.sorted { a, b in
            a.element.priority != b.element.priority ? a.element.priority > b.element.priority : a.offset < b.offset
        }
        for (offset, item) in sorted {
            let box = item.done ? "[x]" : "[ ]"
            let flag = item.priority == .high ? " (!)" : item.priority == .low ? " (low)" : ""
            let age = item.created.formatted(.relative(presentation: .named))
            print("\(offset + 1). \(box) \(item.title)\(flag), added \(age)")
        }
    }
}

struct Done: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Mark an item as done.")

    @OptionGroup var store: Store
    @Argument(help: "The item's number.") var number: Int

    func run() throws {
        var items = try store.load()
        let index = try store.index(of: number, in: items)
        items[index].done = true
        try store.save(items)
        print("done: \(items[index].title)")
    }
}

struct Remove: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Remove an item.", aliases: ["rm"])

    @OptionGroup var store: Store
    @Argument(help: "The item's number.") var number: Int

    func run() throws {
        var items = try store.load()
        let removed = items.remove(at: try store.index(of: number, in: items))
        try store.save(items)
        print("removed: \(removed.title)")
    }
}

struct Clear: ParsableCommand {
    static let configuration = CommandConfiguration(abstract: "Remove the finished items, or with --all, everything.")

    @OptionGroup var store: Store
    @Flag(help: "Remove every item, and the file.") var all = false

    func run() throws {
        if all {
            try? FileManager.default.removeItem(atPath: store.file)
            print("cleared everything")
            return
        }
        let items = try store.load()
        let kept = items.filter { !$0.done }
        try store.save(kept)
        print("removed \(items.count - kept.count) finished items")
    }
}

Todo.main()

// ./run 188                          Nothing to do. Add something: ...
// ./run 188 add buy milk -p high     added 1: buy milk
// ./run 188 add call Ada             added 2: call Ada
// ./run 188                          1. [ ] buy milk (!), added 5 seconds ago
//                                    2. [ ] call Ada, added 3 seconds ago
// ./run 188 done 1                   done: buy milk
// ./run 188 done 9                   Error: there is no item 9; ...
// ./run 188 clear --all              cleared everything

// TRY IT: add a `due` option that takes a date such as 2027-01-31, and show
// overdue items first.
