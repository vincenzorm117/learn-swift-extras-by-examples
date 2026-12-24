// Worked answers for quiz 11: Algorithms and numerics
//
// There is often more than one good answer. If the checks pass, yours is fine.

import Algorithms
import Numerics

// 1. Split the text into groups of n characters, joined by dashes:
// "ABCDEFGH" in groups of 3 is "ABC-DEF-GH". (Lesson 132)
func grouped(_ text: String, by n: Int) -> String {
    text.chunks(ofCount: n).joined(separator: "-")
}

// 2. Return the sum of every run of `size` neighbours. (Lesson 132)
func movingSums(_ numbers: [Int], size: Int) -> [Int] {
    numbers.windows(ofCount: size).map { $0.reduce(0, +) }
}

// 3. Cut the numbers into runs of equal neighbours: [1, 1, 2, 1] gives
// [[1, 1], [2], [1]]. (Lesson 132)
func runs(_ numbers: [Int]) -> [[Int]] {
    numbers.chunked(by: ==).map(Array.init)
}

// 4. Return every pair of different coins that adds up to the target, in
// the order combinations gives them. (Lesson 133)
func pairs(adding target: Int, from coins: [Int]) -> [[Int]] {
    coins.combinations(ofCount: 2).filter { $0.reduce(0, +) == target }
}

// 5. Return every different ordering of the word's letters, sorted.
// (Lesson 133)
func anagrams(of word: String) -> [String] {
    word.uniquePermutations().map { String($0) }.sorted()
}

// 6. Keep the first address for each domain (the part after "@"), in order.
// (Lesson 134)
func firstPerDomain(_ emails: [String]) -> [String] {
    Array(emails.uniqued(on: { $0.split(separator: "@").last.map(String.init) ?? "" }))
}

// 7. Return every card, rank then suit, such as "A♠": all the ranks with
// the first suit, then all with the second, and so on. (Lesson 135)
func deck(ranks: [String], suits: [String]) -> [String] {
    // product varies its second argument fastest, so suits go first.
    product(suits, ranks).map { suit, rank in rank + suit }
}

// 8. Give the turns to the players in rotation: return "PLAYER: TURN" for
// each turn. (Lesson 136)
func rotation(_ players: [String], _ turns: [String]) -> [String] {
    zip(players.cycled(), turns).map { "\($0): \($1)" }
}

// 9. Return every third element, starting with the first. (Lesson 136)
func everyThird(_ items: [Int]) -> [Int] {
    Array(items.striding(by: 3))
}

// 10. Return the names of the three highest scorers, highest first. Names
// with equal scores may come in any order. (Lesson 137)
func podium(_ scores: [String: Int]) -> [String] {
    scores.max(count: 3, sortedBy: { $0.value < $1.value }).reversed().map(\.key)
}

// 11. Return the largest minus the smallest, or nil for an empty array, in
// one pass. (Lesson 137)
func spread(_ values: [Double]) -> Double? {
    values.minAndMax().map { $0.max - $0.min }
}

// 12. Return the largest rise from one number to the next, or nil if there
// are fewer than two numbers. Falls count as negative rises. (Lesson 138)
func biggestRise(_ numbers: [Int]) -> Int? {
    numbers.adjacentPairs().map { $1 - $0 }.max()
}

// 13. Return the index, in the slice's own terms, of its first negative
// number. (Lesson 138)
func firstNegativeIndex(_ numbers: ArraySlice<Int>) -> Int? {
    numbers.indexed().first { $0.element < 0 }?.index
}

// 14. Split the line at commas, trim spaces from each field, and drop the
// empty ones. (Lesson 139)
func fields(_ line: String) -> [String] {
    line.split(separator: ",")
        .map { String($0.trimming(while: \.isWhitespace)) }
        .filter { !$0.isEmpty }
}

// 15. Return the numbers with the odd ones first and the even ones after,
// each keeping their order. (Lesson 140)
func oddsFirst(_ numbers: [Int]) -> [Int] {
    var result = numbers
    result.stablePartition(by: { $0.isMultiple(of: 2) }) // evens move to the end
    return result
}

// 16. The array is sorted. Return the index of the first element that is at
// least `value`, or the array's count if there is none. Use
// partitioningIndex. (Lesson 140)
func firstIndex(atLeast value: Int, in sorted: [Int]) -> Int {
    sorted.partitioningIndex(where: { $0 >= value })
}

// 17. softplus(x) is log(1 + e^x). Write it once for any Real type, using
// log(onePlus:). (Lesson 141)
func softplus<T: Real>(_ x: T) -> T {
    .log(onePlus: .exp(x))
}

// 18. Return both roots of ax² + bx + c = 0 as complex numbers, the one with
// + first: (-b + sqrt(b² - 4ac)) / 2a. (Lesson 142)
func roots(_ a: Double, _ b: Double, _ c: Double) -> (Complex<Double>, Complex<Double>) {
    let root = Complex.sqrt(Complex(b * b - 4 * a * c))
    let twoA = Complex(2 * a)
    return ((Complex(-b) + root) / twoA, (Complex(-b) - root) / twoA)
}

// 19. Are the two numbers equal, give or take 1e-9 in absolute terms (for
// numbers near zero) or 1e-9 relative to their size (for large numbers)?
// (Lesson 143)
func nearlyEqual(_ a: Double, _ b: Double) -> Bool {
    a.isApproximatelyEqual(to: b, absoluteTolerance: 1e-9, relativeTolerance: 1e-9)
}

// 20. Finish this generator, the xorshift method: on each call, change
// `state` with these three steps and then return it.
//     state ^= state << 13
//     state ^= state >> 7
//     state ^= state << 17
// (Lesson 144)
struct Xorshift: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return state
    }
}

// 21. Roll a six-sided die `count` times with a Xorshift seeded with
// `seed`, so the same seed always gives the same rolls. (Lesson 144)
func rolls(seed: UInt64, count: Int) -> [Int] {
    var rng = Xorshift(state: seed)
    return (0..<count).map { _ in Int.random(in: 1...6, using: &rng) }
}

// 22. Return the mean and the median. For an even count, the median is the
// mean of the two middle values. (Lesson 145)
func meanAndMedian(_ values: [Double]) -> (mean: Double, median: Double) {
    let mean = values.reduce(0, +) / Double(values.count)
    let sorted = values.sorted()
    let middle = sorted.count / 2
    let median = sorted.count.isMultiple(of: 2)
        ? (sorted[middle - 1] + sorted[middle]) / 2
        : sorted[middle]
    return (mean, median)
}
