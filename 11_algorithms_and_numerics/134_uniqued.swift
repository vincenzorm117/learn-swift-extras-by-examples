// 134: Removing duplicates: uniqued()
//
// uniqued() keeps the first of each element and drops later repeats, keeping
// the order. Unlike Set(...), the order survives. uniqued(on:) decides what
// counts as a repeat by a property, such as a lower-cased name. It is lazy:
// it remembers what it has seen as you go, and works on endless sequences.
//
// Run: ./run 134

import Algorithms

let visits = ["home", "news", "home", "sport", "news", "weather"]
print(Array(visits.uniqued())) // ["home", "news", "sport", "weather"]

// By a property: keep the first person with each surname.
struct Person {
    let first: String
    let last: String
}
let people = [
    Person(first: "Ada", last: "Byron"),
    Person(first: "Charles", last: "Babbage"),
    Person(first: "Allegra", last: "Byron"),
]
print(people.uniqued(on: \.last).map(\.first)) // ["Ada", "Charles"]

// Ignore case by comparing a lower-cased copy.
let tags = ["Swift", "swift", "iOS", "SWIFT", "ios", "Linux"]
print(Array(tags.uniqued(on: { $0.lowercased() }))) // ["Swift", "iOS", "Linux"]

// Lazy: the first three different numbers of an endless sequence.
let repeating = sequence(first: 1) { $0 % 4 + 1 } // 1, 2, 3, 4, 1, 2, ...
print(Array(repeating.lazy.uniqued().prefix(3))) // [1, 2, 3]

// The elements must be Hashable, so that it can remember them.
struct Point { let x: Int }
// let unique = [Point(x: 1)].uniqued() // ERROR: referencing instance method 'uniqued()' on 'Sequence' requires that 'Point' conform to 'Hashable'

// TRY IT: given a list of email addresses, keep the first address for each
// domain (the part after @).
