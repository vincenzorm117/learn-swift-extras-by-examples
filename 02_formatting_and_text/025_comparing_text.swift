// 025: Comparing and sorting text
//
// String's == and < compare Unicode characters exactly: "B" comes before "a",
// and "file10" before "file9". People expect something else. Foundation's
// comparisons can ignore case and accents, read numbers inside text as
// numbers, and follow a language's own alphabet.
//
// Run: ./run 25

import Foundation

print("apple" < "Banana") // false: every capital comes before every lower-case letter
print("file10" < "file9") // true: "1" comes before "9"

// The Finder's way: case ignored, numbers read as numbers.
print("file10".localizedStandardCompare("file9") == .orderedDescending) // true

let files = ["file10.txt", "File2.txt", "file1.txt", "file9.txt"]
print(files.sorted()) // ["File2.txt", "file1.txt", "file10.txt", "file9.txt"]
print(files.sorted { $0.localizedStandardCompare($1) == .orderedAscending }) // ["file1.txt", "File2.txt", "file9.txt", "file10.txt"]
print(files.sorted(using: .localizedStandard)) // the same, written shorter

// Equal apart from case or accents?
print("Straße".caseInsensitiveCompare("STRASSE") == .orderedSame) // true
print("café".compare("CAFE", options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame) // true
print("Hello World".localizedCaseInsensitiveContains("WORLD")) // true

// Folding removes case and accents, which is handy for search keys.
print("Crème Brûlée".folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)) // creme brulee

// Alphabets differ: in Swedish, "ö" is a letter of its own, after "z".
let swedish = Locale(identifier: "sv_SE")
let english = Locale(identifier: "en_US")
print("öl".compare("zon", locale: english) == .orderedAscending) // true
print("öl".compare("zon", locale: swedish) == .orderedAscending) // false

// TRY IT: sort ["Émile", "eve", "Adam", "zoë"] so case and accents are
// ignored.
