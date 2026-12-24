// 020: Regex literals
//
// A regular expression describes a pattern in text. In Swift, a regex between
// slashes, such as /\d+/, is checked by the compiler, so a broken pattern is
// a build error rather than a crash at run time. Strings then have methods to
// test, find and list matches.
//
// Run: ./run 20

let text = "Order 66 shipped on 2026-07-14, order 7 is late."

// Is there a match anywhere?
print(text.contains(/\d{4}-\d{2}-\d{2}/)) // true

// The first match, if any. The match's output is the text it matched.
if let match = text.firstMatch(of: /\d+/) {
    print(match.output) // 66
}

// Every match.
let numbers = text.matches(of: /\d+/).map { $0.output }
print(numbers) // ["66", "2026", "07", "14", "7"]

// Does the whole string match? Good for checking input.
print("2026-07-14".wholeMatch(of: /\d{4}-\d{2}-\d{2}/) != nil) // true
print("on 2026-07-14".wholeMatch(of: /\d{4}-\d{2}-\d{2}/) != nil) // false

// Options: ignore case.
print(text.matches(of: /order/.ignoresCase()).count) // 2

// A pattern known only at run time, such as one the user typed, uses
// Regex(_:). That can fail, so it throws.
let typed = "[a-z]+ed"
let pattern = try Regex(typed)
print(text.firstMatch(of: pattern)!.output[0].substring!) // shipped

// The compiler reads a literal, so mistakes are caught early.
// let broken = /(\d+/ // ERROR: expected ')'

// TRY IT: count the words in `text` that start with a capital letter.
