// Worked answers for quiz 9: Argument parser
//
// There is often more than one good answer. If the checks pass, yours is fine.

import ArgumentParser


struct Hello: ParsableCommand {
    @Argument var name = "world"
    @Option(name: .shortAndLong) var count = 1
    @Flag var shout = false
}

// 1. Return the arguments that make Hello parse with the name "Ada".
// (Lesson 112)
func adaArguments() -> [String] {
    ["Ada"]
}

// 2. Return the arguments that make Hello parse with the name "Grace" and a
// count of 3, using the short form of the option. (Lesson 113)
func graceThreeTimes() -> [String] {
    ["Grace", "-c", "3"] // options can also come first: ["-c", "3", "Grace"]
}

// 3. Return the arguments that make Hello parse with shout on and the name
// left as "world". (Lesson 114)
func justShout() -> [String] {
    ["--shout"]
}

// 4. Parse the arguments with Hello and return its count, or nil if they do
// not parse. (Lesson 121)
func helloCount(_ arguments: [String]) -> Int? {
    (try? Hello.parse(arguments))?.count
}

// 5. Parse the arguments with Hello. Return "" if they parse, or the error
// message the tool would print otherwise (without the "Error: " in front).
// (Lesson 121)
func helloError(_ arguments: [String]) -> String {
    do {
        _ = try Hello.parse(arguments)
        return ""
    } catch {
        return Hello.message(for: error)
    }
}

// 6. Return the exit code Hello would end with for these arguments: 0 if
// they parse, otherwise the code for the error. (Lesson 121)
func helloExitCode(_ arguments: [String]) -> Int32 {
    do {
        _ = try Hello.parse(arguments)
        return 0
    } catch {
        // --help is an "error" too, but its exit code is 0.
        return Hello.exitCode(for: error).rawValue
    }
}

// 7. Separate the work from the printing, so it can be tested: return the
// lines Hello's run() would print. Each line is "Hello, NAME!", or
// "HELLO, NAME!" when shouting, repeated `count` times. (Lesson 111)
extension Hello {
    func lines() -> [String] {
        let line = "Hello, \(name)!"
        return Array(repeating: shout ? line.uppercased() : line, count: count)
    }
}

struct Lights: ParsableCommand {
    @Flag(inversion: .prefixedNo) var on = true
    @Flag(name: .short) var brightness: Int
}

// 8. Return the arguments that turn the lights off with a brightness of 3,
// in as few characters as you can. (Lesson 114)
func dimAndOff() -> [String] {
    ["--no-on", "-bbb"] // -bbb is -b -b -b; the short name is the first letter
}

struct Between: ParsableCommand {
    @Argument var low: Int
    @Argument var high: Int

    // 9. Throw a ValidationError if low is greater than high. (Lesson 115)
    mutating func validate() throws {
        guard low <= high else {
            throw ValidationError("\(low) is greater than \(high)")
        }
    }
}

// 10. Make Percent readable from text such as "40%": the number must be
// from 0 to 100 and end in "%". Store it as a fraction: "40%" is 0.4.
// (Lesson 116)
struct Percent: ExpressibleByArgument {
    let fraction: Double

    init?(argument: String) {
        guard argument.hasSuffix("%"),
              let number = Double(argument.dropLast()),
              (0...100).contains(number)
        else { return nil }
        fraction = number / 100
    }
}

struct Discount: ParsableCommand {
    @Option var off: Percent
}

enum Priority: Int, Comparable {
    case low = 1, normal, high
    static func < (a: Priority, b: Priority) -> Bool { a.rawValue < b.rawValue }
}

// 11. Priority is Int-backed, but users type "low", "normal" or "high".
// Read those names, and nothing else. (Lesson 116)
extension Priority: ExpressibleByArgument {
    init?(argument: String) {
        switch argument {
        case "low": self = .low
        case "normal": self = .normal
        case "high": self = .high
        default: return nil
        }
    }
}

struct Chore: ParsableCommand {
    @Argument var title: String
    @Option var priority: Priority = .normal
}

// 12. Parse the arguments with Chore and return whether its priority is at
// least .normal. Return false if they do not parse. (Lessons 116 and 121)
func isImportant(_ arguments: [String]) -> Bool {
    guard let chore = try? Chore.parse(arguments) else { return false }
    return chore.priority >= .normal
}

struct Tally: ParsableCommand {
    static let configuration = CommandConfiguration(
        subcommands: [Add.self, Count.self]
    )

    struct Add: ParsableCommand {
        @Argument var numbers: [Int] = []
    }

    struct Count: ParsableCommand {
        @Argument var words: [String] = []
    }
}

// 13. Parse the arguments with Tally as the root command (parseAsRoot), and
// return what the chosen subcommand would print: the sum for add, the number
// of words for count, as text. Return "help" if no subcommand was given, and
// "error" if the arguments do not parse. (Lesson 118)
func tally(_ arguments: [String]) -> String {
    guard let command = try? Tally.parseAsRoot(arguments) else { return "error" }
    switch command {
    case let add as Tally.Add: return String(add.numbers.reduce(0, +))
    case let count as Tally.Count: return String(count.words.count)
    default: return "help" // the root itself: no subcommand given
    }
}

struct Common: ParsableArguments {
    @Flag(name: .shortAndLong) var verbose = false
    @Option var environment = "test"
}

struct Deploy: ParsableCommand {
    @OptionGroup var common: Common
    @Argument var service: String
}

// 14. Return the arguments that make Deploy parse with the service "web",
// verbose on, and the environment "live". (Lesson 120)
func deployLive() -> [String] {
    ["web", "-v", "--environment", "live"]
}

// 15. Finish Export's help: the command is called "export" and its abstract
// is "Write the data to a file.". (Lesson 117)
struct Export: ParsableCommand {
    static var configuration: CommandConfiguration {
        CommandConfiguration(commandName: "export", abstract: "Write the data to a file.")
    }

    @Option(help: "The file to write.") var output = "out.csv"
}
