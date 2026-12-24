// 024: Searching and replacing
//
// Strings can find and replace both plain text and regex matches. The
// replacement can be fixed text or worked out from each match. These methods
// return a new string; their `replace` forms change the string in place.
//
// Run: ./run 24

import Foundation

let messy = "too    many   spaces  here"
print(messy.replacing(/\s+/, with: " ")) // too many spaces here

// Plain text works the same way.
print("cat, hat, bat".replacing("at", with: "og")) // cog, hog, bog

// Work out each replacement from the match.
let prices = "apple 3, pear 12"
let doubled = prices.replacing(/\d+/) { match in
    String(Int(match.output)! * 2)
}
print(doubled) // apple 6, pear 24

// Captures can be used in the replacement too.
let dates = "Due 2026-07-14 and 2026-08-01."
print(dates.replacing(/(\d{4})-(\d{2})-(\d{2})/) { m in "\(m.3)/\(m.2)/\(m.1)" }) // Due 14/07/2026 and 01/08/2026.

// Changing a string in place, and only the first few matches.
var path = "a/b/c/d"
path.replace("/", with: ".", maxReplacements: 2)
print(path) // a.b.c/d

// Splitting on a pattern, and trimming one from the start.
print("one, two,three ,four".split(separator: /\s*,\s*/)) // ["one", "two", "three", "four"]
print("### Title".trimmingPrefix(/#+\s*/)) // Title

// Where are the matches? Ranges can be used to look at the text around them.
let story = "the cat sat on the mat"
let found = story.ranges(of: "the")
print(found.count, story.distance(from: story.startIndex, to: found[1].lowerBound)) // 2 15

// Foundation's older method also replaces text, with options.
print("Hello HELLO hello".replacingOccurrences(of: "hello", with: "bye", options: .caseInsensitive)) // bye bye bye

// TRY IT: turn "snake_case_name" into "snake case name" and then into
// "Snake Case Name".
