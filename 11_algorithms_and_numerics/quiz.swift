// Quiz 11: Algorithms and numerics (lessons 132-145)
//
// Replace each todo() with your own code, then run: ./quiz 11
// Check just one challenge, such as number 3: ./quiz 11 3
// Worked answers: quiz_answers.swift, next to this file

import Algorithms
import Numerics
import QuizSupport // todo(), check() and expect()

// 1. Split the text into groups of n characters, joined by dashes:
// "ABCDEFGH" in groups of 3 is "ABC-DEF-GH". (Lesson 132)
func grouped(_ text: String, by n: Int) -> String {
    todo()
}

// 2. Return the sum of every run of `size` neighbours. (Lesson 132)
func movingSums(_ numbers: [Int], size: Int) -> [Int] {
    todo()
}

// 3. Cut the numbers into runs of equal neighbours: [1, 1, 2, 1] gives
// [[1, 1], [2], [1]]. (Lesson 132)
func runs(_ numbers: [Int]) -> [[Int]] {
    todo()
}

// 4. Return every pair of different coins that adds up to the target, in
// the order combinations gives them. (Lesson 133)
func pairs(adding target: Int, from coins: [Int]) -> [[Int]] {
    todo()
}

// 5. Return every different ordering of the word's letters, sorted.
// (Lesson 133)
func anagrams(of word: String) -> [String] {
    todo()
}

// 6. Keep the first address for each domain (the part after "@"), in order.
// (Lesson 134)
func firstPerDomain(_ emails: [String]) -> [String] {
    todo()
}

// 7. Return every card, rank then suit, such as "A♠": all the ranks with
// the first suit, then all with the second, and so on. (Lesson 135)
func deck(ranks: [String], suits: [String]) -> [String] {
    todo()
}

// 8. Give the turns to the players in rotation: return "PLAYER: TURN" for
// each turn. (Lesson 136)
func rotation(_ players: [String], _ turns: [String]) -> [String] {
    todo()
}

// 9. Return every third element, starting with the first. (Lesson 136)
func everyThird(_ items: [Int]) -> [Int] {
    todo()
}

// 10. Return the names of the three highest scorers, highest first. Names
// with equal scores may come in any order. (Lesson 137)
func podium(_ scores: [String: Int]) -> [String] {
    todo()
}

// 11. Return the largest minus the smallest, or nil for an empty array, in
// one pass. (Lesson 137)
func spread(_ values: [Double]) -> Double? {
    todo()
}

// 12. Return the largest rise from one number to the next, or nil if there
// are fewer than two numbers. Falls count as negative rises. (Lesson 138)
func biggestRise(_ numbers: [Int]) -> Int? {
    todo()
}

// 13. Return the index, in the slice's own terms, of its first negative
// number. (Lesson 138)
func firstNegativeIndex(_ numbers: ArraySlice<Int>) -> Int? {
    todo()
}

// 14. Split the line at commas, trim spaces from each field, and drop the
// empty ones. (Lesson 139)
func fields(_ line: String) -> [String] {
    todo()
}

// 15. Return the numbers with the odd ones first and the even ones after,
// each keeping their order. (Lesson 140)
func oddsFirst(_ numbers: [Int]) -> [Int] {
    todo()
}

// 16. The array is sorted. Return the index of the first element that is at
// least `value`, or the array's count if there is none. Use
// partitioningIndex. (Lesson 140)
func firstIndex(atLeast value: Int, in sorted: [Int]) -> Int {
    todo()
}

// 17. softplus(x) is log(1 + e^x). Write it once for any Real type, using
// log(onePlus:). (Lesson 141)
func softplus<T: Real>(_ x: T) -> T {
    todo()
}

// 18. Return both roots of ax² + bx + c = 0 as complex numbers, the one with
// + first: (-b + sqrt(b² - 4ac)) / 2a. (Lesson 142)
func roots(_ a: Double, _ b: Double, _ c: Double) -> (Complex<Double>, Complex<Double>) {
    todo()
}

// 19. Are the two numbers equal, give or take 1e-9 in absolute terms (for
// numbers near zero) or 1e-9 relative to their size (for large numbers)?
// (Lesson 143)
func nearlyEqual(_ a: Double, _ b: Double) -> Bool {
    todo()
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
        todo()
    }
}

// 21. Roll a six-sided die `count` times with a Xorshift seeded with
// `seed`, so the same seed always gives the same rolls. (Lesson 144)
func rolls(seed: UInt64, count: Int) -> [Int] {
    todo()
}

// 22. Return the mean and the median. For an even count, the median is the
// mean of the two middle values. (Lesson 145)
func meanAndMedian(_ values: [Double]) -> (mean: Double, median: Double) {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "grouped") {
    expect(grouped("ABCDEFGH", by: 3), "ABC-DEF-GH")
    expect(grouped("ABCD", by: 2), "AB-CD")
    expect(grouped("", by: 2), "")
}

check(2, "movingSums") {
    expect(movingSums([1, 2, 3, 4, 5], size: 2), [3, 5, 7, 9])
    expect(movingSums([1, 2, 3], size: 3), [6])
    expect(movingSums([1, 2], size: 3), [])
}

check(3, "runs") {
    expect(runs([1, 1, 2, 1]), [[1, 1], [2], [1]])
    expect(runs([5]), [[5]])
    expect(runs([]), [])
}

check(4, "pairs") {
    expect(pairs(adding: 30, from: [5, 10, 20, 25, 50]), [[5, 25], [10, 20]])
    expect(pairs(adding: 1, from: [5, 10]), [])
}

check(5, "anagrams") {
    expect(anagrams(of: "tea"), ["aet", "ate", "eat", "eta", "tae", "tea"])
    expect(anagrams(of: "aab"), ["aab", "aba", "baa"])
}

check(6, "firstPerDomain") {
    expect(firstPerDomain(["a@x.com", "b@y.org", "c@x.com", "d@z.net", "e@y.org"]),
           ["a@x.com", "b@y.org", "d@z.net"])
}

check(7, "deck") {
    let cards = deck(ranks: ["A", "K"], suits: ["♠", "♥"])
    expect(cards, ["A♠", "K♠", "A♥", "K♥"])
    expect(deck(ranks: Array("A23456789TJQK").map(String.init), suits: ["♠", "♥", "♦", "♣"]).count, 52)
}

check(8, "rotation") {
    expect(rotation(["Ann", "Bo"], ["deal", "bid", "play"]), ["Ann: deal", "Bo: bid", "Ann: play"])
    expect(rotation(["Ann", "Bo", "Cy"], ["deal"]), ["Ann: deal"])
}

check(9, "everyThird") {
    expect(everyThird(Array(1...10)), [1, 4, 7, 10])
    expect(everyThird([]), [])
}

check(10, "podium") {
    expect(podium(["ann": 50, "bob": 90, "cy": 70, "di": 80, "ed": 60]), ["bob", "di", "cy"])
    expect(podium(["solo": 1]), ["solo"])
}

check(11, "spread") {
    expect(spread([3, 9.5, 1, 4]), 8.5)
    expect(spread([]), nil)
}

check(12, "biggestRise") {
    expect(biggestRise([100, 104, 101, 110, 108]), 9)
    expect(biggestRise([5, 4, 1]), -1)
    expect(biggestRise([7]), nil)
}

check(13, "firstNegativeIndex") {
    let numbers = [-1, 4, 5, -2, 8, -3]
    expect(firstNegativeIndex(numbers[1...]), 3)
    expect(firstNegativeIndex(numbers[4...4]), nil)
}

check(14, "fields") {
    expect(fields("  name,  age ,city,,  "), ["name", "age", "city"])
    expect(fields(""), [])
}

check(15, "oddsFirst") {
    expect(oddsFirst([7, 2, 9, 4, 1, 8]), [7, 9, 1, 2, 4, 8])
    expect(oddsFirst([2, 4]), [2, 4])
}

check(16, "firstIndex") {
    let ages = [3, 9, 15, 17, 18, 21, 40]
    expect(firstIndex(atLeast: 18, in: ages), 4)
    expect(firstIndex(atLeast: 0, in: ages), 0)
    expect(firstIndex(atLeast: 99, in: ages), 7)
}

check(17, "softplus") {
    expect(softplus(0.0), 0.6931471805599453, within: 1e-12)
    expect(softplus(-40.0), 4.248354255291589e-18, within: 1e-25)
    expect(Double(softplus(Float(1))), 1.3132616, within: 1e-6)
}

check(18, "roots") {
    expect(roots(1, -3, 2), (Complex(2), Complex(1)))
    expect(roots(1, 2, 5), (Complex(-1, 2), Complex(-1, -2)))
}

check(19, "nearlyEqual") {
    expect(nearlyEqual(0.1 + 0.2, 0.3), true)
    expect(nearlyEqual(Double.sin(.pi), 0), true)
    expect(nearlyEqual(1e12, 1e12 + 1), true)
    expect(nearlyEqual(1, 1.001), false)
    expect(nearlyEqual(0, 1e-6), false)
}

check(20, "Xorshift") {
    var rng = Xorshift(state: 1)
    expect(rng.next(), 1082269761)
    expect(rng.next(), 1152992998833853505)
    var other = Xorshift(state: 1)
    expect(other.next(), 1082269761)
}

check(21, "rolls") {
    let a = rolls(seed: 99, count: 20)
    expect(a.count, 20)
    expect(a.allSatisfy { (1...6).contains($0) }, "every roll is from 1 to 6")
    expect(a == rolls(seed: 99, count: 20), "the same seed gives the same rolls")
    expect(a != rolls(seed: 100, count: 20), "another seed gives other rolls")
}

check(22, "meanAndMedian") {
    expect(meanAndMedian([3, 1, 2]), (2.0, 2.0))
    expect(meanAndMedian([4, 1, 3, 10]), (4.5, 3.5))
}

finish()
