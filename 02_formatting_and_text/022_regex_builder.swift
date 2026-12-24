// 022: RegexBuilder
//
// Long regex literals are hard to read. RegexBuilder writes the same pattern
// as Swift code, one piece per line, with names instead of symbols:
// OneOrMore, Optionally, ChoiceOf, Capture. It builds the same kind of Regex,
// so it works with every method from the last two lessons.
//
// Run: ./run 22

import RegexBuilder

// The same as /(\w+)@(\w+)\.com/
let email = Regex {
    Capture {
        OneOrMore(.word)
    }
    "@"
    Capture {
        OneOrMore(.word)
    }
    ".com"
}

if let match = "ada@example.com".wholeMatch(of: email) {
    print(match.1, match.2) // ada example
}

// A price such as "$12" or "$12.50", with the currency picked from a list.
let price = Regex {
    ChoiceOf {
        "$"
        "€"
        "£"
    }
    OneOrMore(.digit)
    Optionally {
        "."
        Repeat(.digit, count: 2)
    }
}
let text = "Tea $3.50, cake €4, a typo $5.5x"
print(text.matches(of: price).map { $0.output }) // ["$3.50", "€4", "$5"]

// Pieces can be stored and reused, and mixed with regex literals.
let word = OneOrMore(.word)
let pair = Regex {
    Capture { word }
    /\s*=\s*/
    Capture { word }
}
if let match = "color = red".wholeMatch(of: pair) {
    print(match.1, "->", match.2) // color -> red
}

// Anchors pin a match to the start or end of the line.
let startsWithHash = Regex {
    Anchor.startOfLine
    "#"
}
print("# Title".contains(startsWithHash), "not # here".contains(startsWithHash)) // true false

// TRY IT: build a regex for a time such as "09:30", capturing the hours and
// minutes.
