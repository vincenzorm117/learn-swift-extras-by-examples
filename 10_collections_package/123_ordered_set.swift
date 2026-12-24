// 123: OrderedSet: unique, and in order
//
// A Set forgets the order you inserted things in; an Array allows repeats.
// OrderedSet keeps both promises: each element appears once, and they stay
// in insertion order. Lookups are as fast as a Set's, and you can index it
// like an array. It is handy for removing duplicates while keeping order.
//
// Run: ./run 123

import Collections

var tags: OrderedSet = ["swift", "ios", "swift", "server"]
print(tags) // ["swift", "ios", "server"]: the second "swift" was dropped

// append says whether it added the element, and where it is.
print(tags.append("linux"))  // (inserted: true, index: 3)
print(tags.append("ios"))    // (inserted: false, index: 1)

print(tags.contains("server")) // true, as fast as a Set
print(tags[0])                 // swift, by position like an array
print(tags.firstIndex(of: "server") ?? -1) // 2, also fast

tags.insert("cloud", at: 0)
print(tags) // ["cloud", "swift", "ios", "server", "linux"]
tags.remove("ios")
print(tags) // ["cloud", "swift", "server", "linux"]

// Set operations keep the order of the left-hand side.
let wanted: OrderedSet = ["linux", "swift", "web"]
print(tags.intersection(wanted)) // ["swift", "linux"]
print(tags.union(wanted))        // ["cloud", "swift", "server", "linux", "web"]
print(tags.subtracting(wanted))  // ["cloud", "server"]

// Removing duplicates from a list while keeping the first of each.
let visits = ["home", "news", "home", "sport", "news", "weather"]
print(Array(OrderedSet(visits))) // ["home", "news", "sport", "weather"]

// Its elements cannot be replaced by index: that could create a duplicate.
// tags[0] = "swift" // ERROR: cannot assign through subscript: subscript is get-only

// TRY IT: given two lists of names, print everyone in either list, each once,
// in the order they first appear.
