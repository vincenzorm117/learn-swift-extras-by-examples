// 115: Checking the input: validate()
//
// The parser checks types, but not rules such as "at least 1". Put those in
// validate(), which runs after parsing and before run(). Throwing a
// ValidationError there stops the tool with your message, the usage line and
// exit code 64, just like a parsing error. A `transform:` closure changes an
// option's text before it is stored.
//
// Run: ./run 115
// Also try: ./run 115 5 --step 2 and ./run 115 --step 0

import ArgumentParser

struct Countdown: ParsableCommand {
    @Argument var start = 3
    @Option var step = 1
    @Option(transform: { $0.uppercased() }) var message = "liftoff"

    mutating func validate() throws {
        guard step > 0 else {
            throw ValidationError("--step must be at least 1.")
        }
        guard start <= 100 else {
            throw ValidationError("Please count down from 100 or less, not \(start).")
        }
    }

    mutating func run() {
        // run() can rely on the rules: step is never 0 here.
        let numbers = stride(from: start, to: 0, by: -step).map(String.init)
        print((numbers + [message]).joined(separator: " "))
    }
}

Countdown.main()

// ./run 115                     3 2 1 LIFTOFF
// ./run 115 5 --step 2          5 3 1 LIFTOFF
// ./run 115 --message go        3 2 1 GO
// ./run 115 --step 0            Error: --step must be at least 1.
// ./run 115 500                 Error: Please count down from 100 or less, not 500.

// TRY IT: add an --at-least option, and a rule that start must be greater
// than it. Count down only to that number.
