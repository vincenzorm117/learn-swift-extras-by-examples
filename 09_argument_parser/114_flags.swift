// 114: On and off: @Flag
//
// A flag is a name with no value after it: --verbose. A Bool flag is false
// unless it is given. With `inversion:` the tool accepts both --color and
// --no-color. An Int flag counts how often it appears (-v, -vv, -vvv). An
// enum that conforms to EnumerableFlag makes a group where each case is a
// flag of its own.
//
// Run: ./run 114
// Also try: ./run 114 --shout -vv --large and ./run 114 --no-color

import ArgumentParser

enum Size: String, EnumerableFlag {
    case small, medium, large
}

struct Banner: ParsableCommand {
    @Flag var shout = false
    @Flag(inversion: .prefixedNo) var color = true
    @Flag(name: .short) var verbose: Int // how many times -v was given
    @Flag var size: Size = .medium       // one of --small, --medium, --large

    mutating func run() {
        var text = "Hello"
        if shout { text = text.uppercased() + "!" }
        let width = switch size {
        case .small: 10
        case .medium: 20
        case .large: 30
        }
        let line = String(repeating: color ? "*" : "-", count: width)
        print(line)
        print(text)
        print(line)
        if verbose > 0 { print("verbosity: \(verbose)") }
    }
}

Banner.main()

// ./run 114               20 stars, Hello, 20 stars
// ./run 114 --shout -vv   HELLO! between the lines, then verbosity: 2
// ./run 114 --small       10 stars around Hello
// ./run 114 --no-color    dashes instead of stars
// ./run 114 --small --large   Error: Value to be set with flag '--large' had
//                             already been set with flag '--small'

// A Bool flag needs a default, so the tool knows what "not given" means.
// struct Quiet: ParsableCommand { @Flag var quiet: Bool } // ERROR: 'init()' is unavailable: A default value must be provided unless the value type is supported by Flag.

// TRY IT: add an enum Style with cases plain and fancy as an EnumerableFlag,
// with no default. What happens when neither flag is given?
