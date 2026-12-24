// 021: Regex captures
//
// Parentheses in a regex capture the text they match, so you can pull parts
// out. The match's output is a tuple: the whole match first, then one entry
// per capture, with types the compiler knows. A name such as (?<user>...)
// lets you use the capture by name.
//
// Run: ./run 21

let line = "ada@example.com"

if let match = line.wholeMatch(of: /(\w+)@(\w+)\.com/) {
    print(match.output.0) // ada@example.com: the whole match
    print(match.output.1) // ada
    print(match.output.2) // example
    print(match.1) // ada: the same, written shorter
}

// Named captures read better than numbers.
let log = "2026-07-14 ERROR disk full"
if let match = log.firstMatch(of: /(?<date>\S+) (?<level>[A-Z]+) (?<message>.+)/) {
    print(match.level, "-", match.message) // ERROR - disk full
}

// A capture that might not take part is optional.
for size in ["12px", "12"] {
    if let match = size.wholeMatch(of: /(\d+)(px|em)?/) {
        print(match.1, match.2 ?? "no unit") // 12 px, then 12 no unit
    }
}

// Captures are Substrings: views into the original text. Convert them to
// a String or a number to keep them.
let pairs = "a=1, b=22, c=333"
var values: [String: Int] = [:]
for match in pairs.matches(of: /(\w)=(\d+)/) {
    values[String(match.1)] = Int(match.2)
}
print(values.sorted { $0.key < $1.key }) // [(key: "a", value: 1), (key: "b", value: 22), (key: "c", value: 333)]

// The tuple's size is part of the type, so the compiler knows there is no
// third capture.
// let third = line.wholeMatch(of: /(\w+)@(\w+)\.com/)!.3 // ERROR: value of type 'Regex<Regex<(Substring, Substring, Substring)>.RegexOutput>.Match' (aka 'Regex<(Substring, Substring, Substring)>.Match') has no dynamic member '3'

// TRY IT: capture the hours and minutes from "Meet at 14:45".
