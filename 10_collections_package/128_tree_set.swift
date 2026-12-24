// 128: TreeSet: a set that is cheap to copy and change
//
// TreeSet works like Set, but stores its elements in a tree of small nodes
// (a hash array mapped trie). When you copy one and change the copy, only the
// few nodes on the changed path are copied; the rest are shared. A Set copies
// all its storage on the first change. TreeSet suits values that are copied,
// changed a little and kept, such as each step of an undo history.
//
// Run: ./run 128

import Collections

var tags: TreeSet = ["swift", "ios", "server"]
tags.insert("linux")
print(tags.contains("ios"), tags.count) // true 4

// Like a Set, it has no order of its own, and the order can differ from one
// run to the next. Sort it to print it.
print(tags.sorted()) // ["ios", "linux", "server", "swift"]

// The full set algebra, the same as Set.
let wanted: TreeSet = ["linux", "web"]
print(tags.intersection(wanted).sorted()) // ["linux"]
print(tags.union(wanted).count)           // 5
print(tags.subtracting(wanted).sorted())  // ["ios", "server", "swift"]

// Many versions that share most of their storage. Each copy here costs a
// few nodes, not a copy of 10,000 elements.
let big = TreeSet(0..<10_000)
var versions = [big]
for step in 1...5 {
    var next = versions.last!
    next.insert(-step) // one small change per version
    versions.append(next)
}
print(versions.map(\.count)) // [10000, 10001, 10002, 10003, 10004, 10005]
print(versions[0].contains(-1), versions[5].contains(-1)) // false true

// Comparing is also fast when two sets share their nodes: shared parts are
// skipped without looking at their elements.
var same = versions[3]
same.insert(-3) // already there, so nothing changes
print(versions[3] == same, versions[3] == versions[4]) // true false

// Going back to a plain Set is just a conversion.
let plain = Set(tags)
print(plain.count) // 4

// A TreeSet has no order, so there is no "first" by position to sort in place.
// tags.sort() // ERROR: value of type 'TreeSet<String>' has no member 'sort'

// TRY IT: keep a history of TreeSets as words are added one at a time, then
// print which words were added between version 2 and version 4 using
// subtracting.
