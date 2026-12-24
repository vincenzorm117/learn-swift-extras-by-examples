// 131: Putting it together: an LRU cache with OrderedDictionary
//
// A cache keeps answers that were expensive to work out. With room for only
// a few, it must choose what to throw away: "least recently used" (LRU) drops
// the entry nobody has asked for in the longest time. An OrderedDictionary
// keeps entries in order of use: move an entry to the end when it is used,
// and drop from the front when it is full.
//
// Run: ./run 131

import Collections

struct LRUCache<Key: Hashable, Value> {
    let capacity: Int
    private var entries: OrderedDictionary<Key, Value> = [:] // oldest first

    init(capacity: Int) {
        precondition(capacity > 0)
        self.capacity = capacity
    }

    // Reading an entry counts as using it, so it moves to the end.
    mutating func value(for key: Key) -> Value? {
        guard let value = entries.removeValue(forKey: key) else { return nil }
        entries[key] = value // back in, at the end
        return value
    }

    mutating func store(_ value: Value, for key: Key) {
        entries.removeValue(forKey: key)
        entries[key] = value
        if entries.count > capacity {
            entries.removeFirst() // the least recently used
        }
    }

    var keys: [Key] { Array(entries.keys) }
}

var cache = LRUCache<String, Int>(capacity: 3)
cache.store(1, for: "a")
cache.store(2, for: "b")
cache.store(3, for: "c")
print(cache.keys) // ["a", "b", "c"]

_ = cache.value(for: "a") // a is used, so it is now the newest
print(cache.keys) // ["b", "c", "a"]

cache.store(4, for: "d") // full: b goes, the least recently used
print(cache.keys) // ["c", "a", "d"]
print(cache.value(for: "b") ?? -1) // -1: gone

// In use: remember the results of a slow function.
var hits = 0
var misses = 0
var lengths = LRUCache<String, Int>(capacity: 2)

func slowLength(_ word: String) -> Int {
    word.count // imagine this took a second
}

for word in ["swift", "heap", "swift", "deque", "swift", "heap"] {
    if let known = lengths.value(for: word) {
        hits += 1
        print("\(word): \(known) (cached)")
    } else {
        misses += 1
        let length = slowLength(word)
        lengths.store(length, for: word)
        print("\(word): \(length)")
    }
}
print("hits \(hits), misses \(misses)") // hits 2, misses 4
// swift: 5, heap: 4, swift: 5 (cached), deque: 5, swift: 5 (cached), heap: 4
// When deque came in, heap was dropped: swift had been used more recently.

// OrderedDictionary also has move(keys:to:), which moves an entry without
// removing it:  entries.move(keys: [key], to: entries.count)

// TRY IT: give the cache a `hitRate` that counts its own hits and misses,
// instead of keeping the counts outside.
