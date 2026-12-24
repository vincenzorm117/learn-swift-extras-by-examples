// 112: Positional arguments: @Argument
//
// @Argument is a value given by position, with no name in front of it. Its
// type decides how the text is converted: a String stays as it is, an Int
// must be a number. Give it a default value to make it optional to type, or
// make it an array to take any number of values.
//
// Run: ./run 112
// Also try: ./run 112 Ada 3 and ./run 112 Ada 2 Grace Hopper

import ArgumentParser

struct Greet: ParsableCommand {
    @Argument var name: String = "world"
    @Argument var times: Int = 1
    @Argument var others: [String] = [] // takes everything that is left

    mutating func run() {
        for _ in 0..<times {
            print("Hello, \(name)!")
        }
        if !others.isEmpty {
            print("Also hello to \(others.joined(separator: " and ")).")
        }
    }
}

Greet.main()

// ./run 112                       Hello, world!
// ./run 112 Ada 2                 Hello, Ada! (twice)
// ./run 112 Ada 1 Grace Hopper    Hello, Ada!  Also hello to Grace and Hopper.
// ./run 112 Ada lots              Error: The value 'lots' is invalid for '<times>'

// Without a default, an argument must be typed: ./run 112 would then stop
// with "Error: Missing expected argument '<name>'".

// TRY IT: make `times` an Int? with no default. How do you tell "not given"
// apart from a number in run()?
