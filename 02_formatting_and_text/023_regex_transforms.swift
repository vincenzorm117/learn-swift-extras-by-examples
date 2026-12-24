// 023: Turning captures into values
//
// A capture gives a Substring, but you usually want a number, a date or an
// enum. Capture can take a transform that converts the text as it is matched,
// so the output already has the right type. TryCapture is for conversions
// that can fail: if the transform returns nil, that attempt does not match.
//
// Run: ./run 23

import Foundation
import RegexBuilder

// Capture with a transform: the output's type is (Substring, Int).
let number = Regex {
    Capture {
        OneOrMore(.digit)
    } transform: { digits in
        Int(digits)!
    }
}
let total = "3 apples, 12 pears, 5 plums".matches(of: number).map { $0.1 }.reduce(0, +)
print(total) // 20

// TryCapture: the transform returns an optional. nil means "no match here".
enum Level: String {
    case debug, info, error
}
let entry = Regex {
    TryCapture {
        OneOrMore(.word)
    } transform: { word in
        Level(rawValue: String(word))
    }
    ": "
    Capture {
        OneOrMore(.any)
    }
}
for line in ["error: disk full", "shout: hello"] {
    if let match = line.wholeMatch(of: entry) {
        print(match.1, "|", match.2) // error | disk full
    } else {
        print("not a log line:", line) // not a log line: shout: hello
    }
}

// Foundation's parsers can be used as regex parts too, and give typed values.
let us = Locale(identifier: "en_US")
let reading = Regex {
    "Temp: "
    Capture(.localizedDouble(locale: us))
}
if let match = "Temp: 1,021.5".wholeMatch(of: reading) {
    print(match.1 + 1) // 1022.5: already a Double
}

// TRY IT: capture "x=3,y=-4" into two Ints with TryCapture.
