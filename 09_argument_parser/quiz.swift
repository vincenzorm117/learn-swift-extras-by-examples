// Quiz 9: Argument parser (lessons 111-121)
//
// Replace each todo() with your own code, then run: ./quiz 9
// Check just one challenge, such as number 3: ./quiz 9 3
// Worked answers: quiz_answers.swift, next to this file
//
// The commands here are never run with main(): the checks call parse(_:)
// with a list of arguments, as if they had been typed after the tool's name
// (lesson 121).

import ArgumentParser
import QuizSupport // todo(), check() and expect()

struct Hello: ParsableCommand {
    @Argument var name = "world"
    @Option(name: .shortAndLong) var count = 1
    @Flag var shout = false
}

// 1. Return the arguments that make Hello parse with the name "Ada".
// (Lesson 112)
func adaArguments() -> [String] {
    todo()
}

// 2. Return the arguments that make Hello parse with the name "Grace" and a
// count of 3, using the short form of the option. (Lesson 113)
func graceThreeTimes() -> [String] {
    todo()
}

// 3. Return the arguments that make Hello parse with shout on and the name
// left as "world". (Lesson 114)
func justShout() -> [String] {
    todo()
}

// 4. Parse the arguments with Hello and return its count, or nil if they do
// not parse. (Lesson 121)
func helloCount(_ arguments: [String]) -> Int? {
    todo()
}

// 5. Parse the arguments with Hello. Return "" if they parse, or the error
// message the tool would print otherwise (without the "Error: " in front).
// (Lesson 121)
func helloError(_ arguments: [String]) -> String {
    todo()
}

// 6. Return the exit code Hello would end with for these arguments: 0 if
// they parse, otherwise the code for the error. (Lesson 121)
func helloExitCode(_ arguments: [String]) -> Int32 {
    todo()
}

// 7. Separate the work from the printing, so it can be tested: return the
// lines Hello's run() would print. Each line is "Hello, NAME!", or
// "HELLO, NAME!" when shouting, repeated `count` times. (Lesson 111)
extension Hello {
    func lines() -> [String] {
        todo()
    }
}

struct Lights: ParsableCommand {
    @Flag(inversion: .prefixedNo) var on = true
    @Flag(name: .short) var brightness: Int
}

// 8. Return the arguments that turn the lights off with a brightness of 3,
// in as few characters as you can. (Lesson 114)
func dimAndOff() -> [String] {
    todo()
}

struct Between: ParsableCommand {
    @Argument var low: Int
    @Argument var high: Int

    // 9. Throw a ValidationError if low is greater than high. (Lesson 115)
    mutating func validate() throws {
        todo()
    }
}

// 10. Make Percent readable from text such as "40%": the number must be
// from 0 to 100 and end in "%". Store it as a fraction: "40%" is 0.4.
// (Lesson 116)
struct Percent: ExpressibleByArgument {
    let fraction: Double

    init?(argument: String) {
        todo()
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
        todo()
    }
}

struct Chore: ParsableCommand {
    @Argument var title: String
    @Option var priority: Priority = .normal
}

// 12. Parse the arguments with Chore and return whether its priority is at
// least .normal. Return false if they do not parse. (Lessons 116 and 121)
func isImportant(_ arguments: [String]) -> Bool {
    todo()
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
    todo()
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
    todo()
}

// 15. Finish Export's help: the command is called "export" and its abstract
// is "Write the data to a file.". (Lesson 117)
struct Export: ParsableCommand {
    static var configuration: CommandConfiguration {
        todo()
    }

    @Option(help: "The file to write.") var output = "out.csv"
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "adaArguments") {
    let hello = try? Hello.parse(adaArguments())
    expect(hello?.name, "Ada")
    expect(hello?.count, 1)
}

check(2, "graceThreeTimes") {
    let arguments = graceThreeTimes()
    let hello = try? Hello.parse(arguments)
    expect(hello?.name, "Grace")
    expect(hello?.count, 3)
    expect(arguments.contains("-c"), "use -c, the short form")
}

check(3, "justShout") {
    let hello = try? Hello.parse(justShout())
    expect(hello?.shout, true)
    expect(hello?.name, "world")
}

check(4, "helloCount") {
    expect(helloCount(["--count", "4"]), 4)
    expect(helloCount(["Ada"]), 1)
    expect(helloCount(["--count", "many"]), nil)
}

check(5, "helloError") {
    expect(helloError(["Ada"]), "")
    expect(helloError(["--count", "x"]), "The value 'x' is invalid for '--count <count>'")
    expect(helloError(["a", "b"]), "Unexpected argument 'b'")
}

check(6, "helloExitCode") {
    expect(helloExitCode(["Ada", "-c", "2"]), 0)
    expect(helloExitCode(["--nope"]), 64)
    expect(helloExitCode(["--help"]), 0)
}

check(7, "lines") {
    let quiet = try? Hello.parse(["Ada", "-c", "2"])
    expect(quiet?.lines(), ["Hello, Ada!", "Hello, Ada!"])
    let loud = try? Hello.parse(["--shout"])
    expect(loud?.lines(), ["HELLO, WORLD!"])
}

check(8, "dimAndOff") {
    let arguments = dimAndOff()
    let lights = try? Lights.parse(arguments)
    expect(lights?.on, false)
    expect(lights?.brightness, 3)
    expect(arguments.joined().count <= 11, "repeat the short flag in one word")
}

check(9, "validate") {
    expect((try? Between.parse(["1", "5"]))?.high, 5)
    expect((try? Between.parse(["5", "5"]))?.low, 5)
    expect((try? Between.parse(["6", "5"])) == nil, "6 5 should be refused")
}

check(10, "Percent") {
    expect(Percent(argument: "40%")?.fraction, 0.4)
    expect(Percent(argument: "100%")?.fraction, 1.0)
    expect(Percent(argument: "40") == nil, "40 has no % sign")
    expect(Percent(argument: "120%") == nil, "120% is over 100")
    expect((try? Discount.parse(["--off", "25%"]))?.off.fraction, 0.25)
}

check(11, "Priority") {
    expect(Priority(argument: "high"), .high)
    expect(Priority(argument: "low"), .low)
    expect(Priority(argument: "3"), nil)
    expect((try? Chore.parse(["write quiz", "--priority", "high"]))?.priority, .high)
}

check(12, "isImportant") {
    expect(isImportant(["call mum"]), true)
    expect(isImportant(["tidy desk", "--priority", "low"]), false)
    expect(isImportant(["fix bug", "--priority", "high"]), true)
    expect(isImportant(["x", "--priority", "urgent"]), false)
}

check(13, "tally") {
    expect(tally(["add", "2", "3", "4"]), "9")
    expect(tally(["count", "a", "b"]), "2")
    expect(tally([]), "help")
    expect(tally(["add", "two"]), "error")
}

check(14, "deployLive") {
    let deploy = try? Deploy.parse(deployLive())
    expect(deploy?.service, "web")
    expect(deploy?.common.verbose, true)
    expect(deploy?.common.environment, "live")
}

check(15, "Export") {
    let help = Export.helpMessage()
    expect(help.hasPrefix("OVERVIEW: Write the data to a file."), "the abstract comes first in help")
    expect(help.contains("USAGE: export"), "the usage line names the command")
}

finish()
