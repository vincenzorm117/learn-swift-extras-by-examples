// Quiz 10: The collections package (lessons 122-131)
//
// Replace each todo() with your own code, then run: ./quiz 10
// Check just one challenge, such as number 3: ./quiz 10 3
// Worked answers: quiz_answers.swift, next to this file

import Collections
import QuizSupport // todo(), check() and expect()

// 1. Return the last three numbers, in order, by keeping a Deque that never
// holds more than three. (Lesson 122)
func lastThree(_ numbers: [Int]) -> [Int] {
    todo()
}

// 2. Move the first n elements to the back, one at a time: [1, 2, 3, 4]
// rotated by 1 is [2, 3, 4, 1]. (Lesson 122)
func rotated(_ items: Deque<Int>, by n: Int) -> Deque<Int> {
    todo()
}

// 3. Is the text the same backwards? Ignore case and anything that is not a
// letter. Compare popFirst() and popLast() of a Deque. (Lesson 122)
func isPalindrome(_ text: String) -> Bool {
    todo()
}

// 4. Remove repeats, keeping the first of each, in order. (Lesson 123)
func uniqueInOrder(_ words: [String]) -> [String] {
    todo()
}

// 5. Return the first number that appears for a second time, or nil. Use the
// result of OrderedSet's append. (Lesson 123)
func firstRepeat(_ numbers: [Int]) -> Int? {
    todo()
}

// 6. Return everything in either list, each once: first the ones from `a`
// in their order, then the new ones from `b` in theirs. (Lesson 123)
func combined(_ a: [String], _ b: [String]) -> OrderedSet<String> {
    todo()
}

// 7. Count the words, separated by spaces, keeping them in the order they
// first appear. (Lesson 124)
func wordCounts(_ text: String) -> OrderedDictionary<String, Int> {
    todo()
}

// 8. Return the key of the first entry whose value is at least `minimum`, or
// nil. (Lesson 124)
func firstKey(atLeast minimum: Int, in scores: OrderedDictionary<String, Int>) -> String? {
    todo()
}

// 9. Return the dictionary with `key` moved to the front, if it is there.
// The others keep their order. (Lesson 124)
func movedToFront(_ key: String, in items: OrderedDictionary<String, Int>) -> OrderedDictionary<String, Int> {
    todo()
}

// 10. Return the k smallest numbers, smallest first, using a Heap.
// (Lesson 125)
func smallest(_ k: Int, of numbers: [Int]) -> [Int] {
    todo()
}

// 11. Return the k-th largest number (k = 1 is the largest), or nil if there
// are fewer than k. Keep a heap of at most k numbers. (Lesson 125)
func kthLargest(_ k: Int, of numbers: [Int]) -> Int? {
    todo()
}

// 12. Return the names in the order their times say, earliest first. Equal
// times keep the order of the input. Use a Heap. (Lesson 130)
func runOrder(_ events: [(name: String, time: Int)]) -> [String] {
    todo()
}

// 13. Return the numbers from 1 to n that are not in `seen`, in order. Use a
// BitSet. (Lesson 126)
func missing(_ seen: [Int], upTo n: Int) -> [Int] {
    todo()
}

// 14. Return the primes below n, by removing multiples from a BitSet (or
// setting bits in a BitArray). (Lessons 126 and 127)
func primes(below n: Int) -> [Int] {
    todo()
}

// 15. Return the eight bits of the byte, lowest bit first: 6 gives
// [false, true, true, false, false, false, false, false]. (Lesson 127)
func bits(of byte: UInt8) -> [Bool] {
    todo()
}

// 16. Return the words in `new` that are not in `old`, sorted. (Lesson 128)
func added(from old: TreeSet<String>, to new: TreeSet<String>) -> [String] {
    todo()
}

// 17. Start from `base` and apply each change in turn. Return every version:
// the base first, then one after each change. (Lesson 129)
func versions(of base: TreeDictionary<String, Int>,
              applying changes: [(key: String, value: Int)]) -> [TreeDictionary<String, Int>] {
    todo()
}

// 18. Finish this cache, which keeps at most `capacity` entries and drops the
// least recently used one. Reading and storing both count as using it.
// (Lesson 131)
struct RecentCache {
    let capacity: Int
    private(set) var entries: OrderedDictionary<String, String> = [:]

    init(capacity: Int) {
        self.capacity = capacity
    }

    mutating func get(_ key: String) -> String? {
        todo()
    }

    mutating func put(_ key: String, _ value: String) {
        todo()
    }
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "lastThree") {
    expect(lastThree([1, 2, 3, 4, 5]), [3, 4, 5])
    expect(lastThree([9]), [9])
    expect(lastThree([]), [])
}

check(2, "rotated") {
    expect(Array(rotated([1, 2, 3, 4], by: 1)), [2, 3, 4, 1])
    expect(Array(rotated([1, 2, 3, 4], by: 3)), [4, 1, 2, 3])
    expect(Array(rotated([], by: 2)), [])
}

check(3, "isPalindrome") {
    expect(isPalindrome("Never odd or even"), true)
    expect(isPalindrome("A man, a plan, a canal: Panama!"), true)
    expect(isPalindrome("swift"), false)
    expect(isPalindrome(""), true)
}

check(4, "uniqueInOrder") {
    expect(uniqueInOrder(["b", "a", "b", "c", "a"]), ["b", "a", "c"])
    expect(uniqueInOrder([]), [])
}

check(5, "firstRepeat") {
    expect(firstRepeat([3, 1, 4, 1, 5, 3]), 1)
    expect(firstRepeat([1, 2, 3]), nil)
}

check(6, "combined") {
    expect(Array(combined(["x", "y"], ["z", "y", "w"])), ["x", "y", "z", "w"])
    expect(Array(combined(["a", "a"], [])), ["a"])
}

check(7, "wordCounts") {
    let counts = wordCounts("to be or not to be")
    expect(Array(counts.keys), ["to", "be", "or", "not"])
    expect(Array(counts.values), [2, 2, 1, 1])
}

check(8, "firstKey") {
    let scores: OrderedDictionary = ["ann": 40, "bob": 75, "cy": 90]
    expect(firstKey(atLeast: 70, in: scores), "bob")
    expect(firstKey(atLeast: 95, in: scores), nil)
}

check(9, "movedToFront") {
    let items: OrderedDictionary = ["a": 1, "b": 2, "c": 3]
    expect(Array(movedToFront("c", in: items).keys), ["c", "a", "b"])
    expect(movedToFront("c", in: items)["c"], 3)
    expect(Array(movedToFront("z", in: items).keys), ["a", "b", "c"])
}

check(10, "smallest") {
    expect(smallest(3, of: [9, 4, 7, 1, 8, 2]), [1, 2, 4])
    expect(smallest(5, of: [3, 1]), [1, 3])
}

check(11, "kthLargest") {
    expect(kthLargest(1, of: [3, 9, 4]), 9)
    expect(kthLargest(2, of: [3, 9, 4, 7]), 7)
    expect(kthLargest(4, of: [3, 9, 4]), nil)
}

check(12, "runOrder") {
    expect(runOrder([("lunch", 12), ("wake", 7), ("tea", 12), ("work", 9)]),
           ["wake", "work", "lunch", "tea"])
    expect(runOrder([]), [])
}

check(13, "missing") {
    expect(missing([2, 5, 1, 9], upTo: 6), [3, 4, 6])
    expect(missing([], upTo: 3), [1, 2, 3])
}

check(14, "primes") {
    expect(primes(below: 30), [2, 3, 5, 7, 11, 13, 17, 19, 23, 29])
    expect(primes(below: 2), [])
}

check(15, "bits") {
    expect(bits(of: 6), [false, true, true, false, false, false, false, false])
    expect(bits(of: 128), [false, false, false, false, false, false, false, true])
}

check(16, "added") {
    expect(added(from: ["a", "b"], to: ["b", "d", "c"]), ["c", "d"])
    expect(added(from: ["a"], to: ["a"]), [])
}

check(17, "versions") {
    let all = versions(of: ["x": 1], applying: [("y", 2), ("x", 5)])
    expect(all.count, 3)
    expect(all.map { $0["x"] }, [1, 1, 5])
    expect(all.map { $0["y"] }, [nil, 2, 2])
}

check(18, "RecentCache") {
    var cache = RecentCache(capacity: 2)
    cache.put("a", "1")
    cache.put("b", "2")
    expect(cache.get("a"), "1")    // a is now the most recent
    cache.put("c", "3")            // so b is dropped
    expect(cache.get("b"), nil)
    expect(Array(cache.entries.keys), ["a", "c"])
    cache.put("a", "10")           // updating also counts as using
    expect(Array(cache.entries.keys), ["c", "a"])
    expect(cache.get("a"), "10")
}

finish()
