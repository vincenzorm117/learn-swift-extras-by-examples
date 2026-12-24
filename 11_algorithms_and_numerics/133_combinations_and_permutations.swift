// 133: Combinations and permutations
//
// combinations(ofCount:) gives every way to choose k elements when order does
// not matter: a team of two from four people. permutations(ofCount:) gives
// every ordering, where order does matter: first and second place. Both are
// lazy, so they work out each result only when you ask for it, which matters
// because the counts grow very fast.
//
// Run: ./run 133

import Algorithms

let people = ["Ana", "Ben", "Cy", "Di"]

// Every pair, each once: Ana+Ben is the same team as Ben+Ana.
for team in people.combinations(ofCount: 2) {
    print(team)
}
// ["Ana", "Ben"] ["Ana", "Cy"] ["Ana", "Di"] ["Ben", "Cy"] ["Ben", "Di"] ["Cy", "Di"]
print(people.combinations(ofCount: 2).count) // 6

// A range of sizes: every subset of up to 2 people, including nobody.
print(people.combinations(ofCount: 0...2).count) // 11: 1 + 4 + 6

// Orderings of 2: Ana then Ben differs from Ben then Ana.
print(people.permutations(ofCount: 2).count) // 12
print(people.permutations(ofCount: 2).prefix(3).map { $0.joined(separator: ">") })
// ["Ana>Ben", "Ana>Cy", "Ana>Di"]

// With no count, every ordering of all of them.
print([1, 2, 3].permutations().map { $0 })
// [[1, 2, 3], [1, 3, 2], [2, 1, 3], [2, 3, 1], [3, 1, 2], [3, 2, 1]]

// Repeated elements give repeated orderings; uniquePermutations skips them.
print("aab".permutations().count)              // 6
print("aab".uniquePermutations().map { String($0) }) // ["aab", "aba", "baa"]

// Which two coins make exactly 30?
let coins = [5, 10, 20, 25, 50]
let pairs = coins.combinations(ofCount: 2).filter { $0.reduce(0, +) == 30 }
print(pairs) // [[5, 25], [10, 20]]

// Lazy means cheap to start: 20 choose 10 is 184,756, but only 2 are made.
print(Array(0..<20).combinations(ofCount: 10).prefix(2).map { $0.count }) // [10, 10]

// TRY IT: find every three-letter "word" you can make from the letters of
// "team" without reusing a letter. How many are there?
