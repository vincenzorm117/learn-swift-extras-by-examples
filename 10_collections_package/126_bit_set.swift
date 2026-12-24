// 126: BitSet: a set of small integers
//
// BitSet stores a set of non-negative integers as one bit each: bit 5 is on
// if 5 is in the set. That makes it tiny and very fast for things such as
// "which days are booked" or "which ids have been seen". It is always sorted.
// It is only a good fit when the numbers are small, because the storage grows
// with the largest one.
//
// Run: ./run 126

import Collections

var booked: BitSet = [3, 1, 4, 15, 9]
print(booked)           // [1, 3, 4, 9, 15]: always in order
print(booked.contains(4), booked.contains(5)) // true false
print(booked.count)     // 5

booked.insert(2)
booked.remove(15)
print(booked) // [1, 2, 3, 4, 9]

// The usual set operations, much faster than on a Set<Int>.
let weekend: BitSet = [6, 7]
let free = BitSet(1...7).subtracting(booked)
print(free)                          // [5, 6, 7]
print(free.intersection(weekend))    // [6, 7]
print(booked.union(weekend))         // [1, 2, 3, 4, 6, 7, 9]
print(booked.isDisjoint(with: weekend)) // true

// It also knows its smallest and largest member, at once.
print(booked.min() ?? -1, booked.max() ?? -1) // 1 9

// Find the numbers below 30 that are not multiples of 2, 3 or 5.
var candidates = BitSet(1..<30)
for divisor in [2, 3, 5] {
    for multiple in stride(from: divisor, to: 30, by: divisor) {
        candidates.remove(multiple)
    }
}
print(candidates) // [1, 7, 11, 13, 17, 19, 23, 29]

// Only non-negative numbers fit: there is no bit -1.
// booked.insert(-1) // crashes at run time with: Fatal error: Value out of range

// TRY IT: make a BitSet of the days in a 31-day month that are Mondays,
// if the 1st is a Wednesday.
