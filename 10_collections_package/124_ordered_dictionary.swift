// 124: OrderedDictionary: keys in insertion order
//
// A Dictionary prints its keys in an order that can change from run to run.
// OrderedDictionary keeps them in the order they were added, and lets you
// reach entries by position as well as by key. That makes output steady, and
// suits things where order matters: settings, table columns, JSON fields.
//
// Run: ./run 124

import Collections

var stock: OrderedDictionary = ["apples": 5, "pears": 2]
stock["plums"] = 7        // new keys go at the end
stock["apples"] = 4       // changing a value keeps its place
print(stock)              // ["apples": 4, "pears": 2, "plums": 7]

print(stock["pears"] ?? 0) // 2, by key as usual
print(stock.keys)          // ["apples", "pears", "plums"]
print(stock.values)        // [4, 2, 7]

// By position, through `elements`: each element is a (key, value) pair.
let first = stock.elements[0]
print(first.key, first.value) // apples 4
print(stock.index(forKey: "plums") ?? -1) // 2

// Insert at a chosen place, if the key is new.
stock.updateValue(9, forKey: "figs", insertingAt: 0)
print(stock.keys) // ["figs", "apples", "pears", "plums"]

// Removing keeps the others in order.
stock.removeValue(forKey: "apples")
print(stock.keys) // ["figs", "pears", "plums"]

// Reorder in place, by any rule.
stock.sort { $0.value > $1.value } // most first
print(stock) // ["figs": 9, "plums": 7, "pears": 2]

// Counting words, with the words in the order they first appear.
var counts: OrderedDictionary<String, Int> = [:]
for word in "the cat and the hat and the bat".split(separator: " ") {
    counts[String(word), default: 0] += 1
}
print(counts) // ["the": 3, "cat": 1, "and": 2, "hat": 1, "bat": 1]

// There is no stock[0] for "the first entry": with Int keys, a number in the
// subscript could mean a key or a position. So positions go through
// `elements`, and the subscript always means a key.

// TRY IT: move "pears" to the front of stock. Look for a method named
// move(keys:to:) on OrderedDictionary.
