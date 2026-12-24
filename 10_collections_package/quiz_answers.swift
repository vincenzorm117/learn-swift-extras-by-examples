// Worked answers for quiz 10: The collections package
//
// There is often more than one good answer. If the checks pass, yours is fine.

import Collections

// 1. Return the last three numbers, in order, by keeping a Deque that never
// holds more than three. (Lesson 122)
func lastThree(_ numbers: [Int]) -> [Int] {
    var recent = Deque<Int>()
    for n in numbers {
        recent.append(n)
        if recent.count > 3 { recent.removeFirst() }
    }
    return Array(recent)
}

// 2. Move the first n elements to the back, one at a time: [1, 2, 3, 4]
// rotated by 1 is [2, 3, 4, 1]. (Lesson 122)
func rotated(_ items: Deque<Int>, by n: Int) -> Deque<Int> {
    var result = items
    for _ in 0..<n {
        guard let first = result.popFirst() else { break }
        result.append(first)
    }
    return result
}

// 3. Is the text the same backwards? Ignore case and anything that is not a
// letter. Compare popFirst() and popLast() of a Deque. (Lesson 122)
func isPalindrome(_ text: String) -> Bool {
    var letters = Deque(text.lowercased().filter(\.isLetter))
    while letters.count > 1 {
        if letters.popFirst() != letters.popLast() { return false }
    }
    return true
}

// 4. Remove repeats, keeping the first of each, in order. (Lesson 123)
func uniqueInOrder(_ words: [String]) -> [String] {
    Array(OrderedSet(words))
}

// 5. Return the first number that appears for a second time, or nil. Use the
// result of OrderedSet's append. (Lesson 123)
func firstRepeat(_ numbers: [Int]) -> Int? {
    var seen = OrderedSet<Int>()
    for n in numbers where !seen.append(n).inserted {
        return n
    }
    return nil
}

// 6. Return everything in either list, each once: first the ones from `a`
// in their order, then the new ones from `b` in theirs. (Lesson 123)
func combined(_ a: [String], _ b: [String]) -> OrderedSet<String> {
    OrderedSet(a).union(b)
}

// 7. Count the words, separated by spaces, keeping them in the order they
// first appear. (Lesson 124)
func wordCounts(_ text: String) -> OrderedDictionary<String, Int> {
    var counts: OrderedDictionary<String, Int> = [:]
    for word in text.split(separator: " ") {
        counts[String(word), default: 0] += 1
    }
    return counts
}

// 8. Return the key of the first entry whose value is at least `minimum`, or
// nil. (Lesson 124)
func firstKey(atLeast minimum: Int, in scores: OrderedDictionary<String, Int>) -> String? {
    scores.elements.first { $0.value >= minimum }?.key
}

// 9. Return the dictionary with `key` moved to the front, if it is there.
// The others keep their order. (Lesson 124)
func movedToFront(_ key: String, in items: OrderedDictionary<String, Int>) -> OrderedDictionary<String, Int> {
    var result = items
    if let value = result.removeValue(forKey: key) {
        result.updateValue(value, forKey: key, insertingAt: 0)
    }
    return result // or: result.move(keys: [key], to: 0)
}

// 10. Return the k smallest numbers, smallest first, using a Heap.
// (Lesson 125)
func smallest(_ k: Int, of numbers: [Int]) -> [Int] {
    var heap = Heap(numbers)
    var result: [Int] = []
    while result.count < k, let next = heap.popMin() {
        result.append(next)
    }
    return result
}

// 11. Return the k-th largest number (k = 1 is the largest), or nil if there
// are fewer than k. Keep a heap of at most k numbers. (Lesson 125)
func kthLargest(_ k: Int, of numbers: [Int]) -> Int? {
    var largest = Heap<Int>() // the k largest so far; its min is the answer
    for n in numbers {
        largest.insert(n)
        if largest.count > k { largest.removeMin() }
    }
    return largest.count == k ? largest.min : nil
}

// 12. Return the names in the order their times say, earliest first. Equal
// times keep the order of the input. Use a Heap. (Lesson 130)
struct Timed: Comparable {
    let time: Int
    let order: Int
    let name: String
    static func < (a: Timed, b: Timed) -> Bool { (a.time, a.order) < (b.time, b.order) }
}

func runOrder(_ events: [(name: String, time: Int)]) -> [String] {
    var heap = Heap<Timed>()
    for (order, event) in events.enumerated() {
        heap.insert(Timed(time: event.time, order: order, name: event.name))
    }
    var names: [String] = []
    while let next = heap.popMin() {
        names.append(next.name)
    }
    return names
}

// 13. Return the numbers from 1 to n that are not in `seen`, in order. Use a
// BitSet. (Lesson 126)
func missing(_ seen: [Int], upTo n: Int) -> [Int] {
    Array(BitSet(1...n).subtracting(seen))
}

// 14. Return the primes below n, by removing multiples from a BitSet (or
// setting bits in a BitArray). (Lessons 126 and 127)
func primes(below n: Int) -> [Int] {
    guard n > 2 else { return [] }
    var candidates = BitSet(2..<n)
    for p in 2..<n where p * p < n && candidates.contains(p) {
        for multiple in stride(from: p * p, to: n, by: p) {
            candidates.remove(multiple)
        }
    }
    return Array(candidates)
}

// 15. Return the eight bits of the byte, lowest bit first: 6 gives
// [false, true, true, false, false, false, false, false]. (Lesson 127)
func bits(of byte: UInt8) -> [Bool] {
    Array(BitArray(bitPattern: byte))
}

// 16. Return the words in `new` that are not in `old`, sorted. (Lesson 128)
func added(from old: TreeSet<String>, to new: TreeSet<String>) -> [String] {
    new.subtracting(old).sorted()
}

// 17. Start from `base` and apply each change in turn. Return every version:
// the base first, then one after each change. (Lesson 129)
func versions(of base: TreeDictionary<String, Int>,
              applying changes: [(key: String, value: Int)]) -> [TreeDictionary<String, Int>] {
    var all = [base]
    for change in changes {
        var next = all.last! // cheap: shares storage with the previous version
        next[change.key] = change.value
        all.append(next)
    }
    return all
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
        guard let value = entries.removeValue(forKey: key) else { return nil }
        entries[key] = value
        return value
    }

    mutating func put(_ key: String, _ value: String) {
        entries.removeValue(forKey: key)
        entries[key] = value
        if entries.count > capacity { entries.removeFirst() }
    }
}
