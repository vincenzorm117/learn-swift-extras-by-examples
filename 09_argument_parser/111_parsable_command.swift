// 111: A command-line tool: ParsableCommand
//
// swift-argument-parser turns a struct into a command-line tool. Conform it
// to ParsableCommand and put the work in run(). Calling main() reads the
// command line, fills in the struct, and calls run(). It also gives you
// --help for free, and clear error messages for wrong input.
//
// Run: ./run 111
// Also try: ./run 111 --help

import ArgumentParser

struct Hello: ParsableCommand {
    mutating func run() {
        print("Hello, world!")
    }
}

// The same as the @main attribute on the struct, written as a plain call.
Hello.main()

// ./run 111           Hello, world!
// ./run 111 --help    USAGE: hello, then OPTIONS: -h, --help
// ./run 111 extra     Error: Unexpected argument 'extra'  (and exit code 64)

// The command's name in help comes from the type: Hello becomes "hello".

// TRY IT: rename the struct to GreetEveryone and look at --help again.
