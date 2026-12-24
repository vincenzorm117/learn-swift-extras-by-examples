// 113: Named options: @Option
//
// An @Option is a value with a name in front: --count 3 or --count=3. Options
// can come in any order, which makes a long command easier to read than
// positions. `name:` adds a short form like -c. An array option can be given
// many times.
//
// Run: ./run 113
// Also try: ./run 113 --count 3 and ./run 113 -c 2 --word hi --word there

import ArgumentParser

struct Repeat: ParsableCommand {
    @Option(name: .shortAndLong) var count = 1 // the type, Int, comes from the default
    @Option var separator = ", "
    @Option(name: .customLong("word")) var words: [String] = []
    @Option var prefix: String? // nil when not given

    mutating func run() {
        let phrase = words.isEmpty ? "echo" : words.joined(separator: " ")
        let line = Array(repeating: phrase, count: count).joined(separator: separator)
        print((prefix ?? "") + line)
    }
}

Repeat.main()

// ./run 113                                 echo
// ./run 113 --count 3                       echo, echo, echo
// ./run 113 -c 2 --separator=" | "          echo | echo
// ./run 113 --word hi --word there -c 2     hi there, hi there
// ./run 113 --prefix "> "                   > echo
// ./run 113 --count                         Error: Missing value for '--count <count>'

// The property name becomes the option name, with camelCase turned into
// dashes: a property `maxCount` would be --max-count.

// TRY IT: add an --uppercase option of type Bool? What do you have to type
// for it? (The next lesson has a better way.)
