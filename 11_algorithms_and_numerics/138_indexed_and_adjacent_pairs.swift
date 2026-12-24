// 138: indexed() and adjacentPairs()
//
// enumerated() counts from 0, which is only an index for arrays. indexed()
// pairs each element with its real index, which also works for slices and
// strings. adjacentPairs() gives each element with the next one: the natural
// way to look at changes between neighbours.
//
// Run: ./run 138

import Algorithms

let fruits = ["apple", "banana", "cherry", "damson"]
let lastTwo = fruits[2...] // a slice: its indices are 2 and 3

for (index, fruit) in lastTwo.indexed() {
    print(index, fruit, lastTwo[index]) // the index works with the slice
}
// 2 cherry cherry
// 3 damson damson

// enumerated() counts from 0, which is not an index of this slice.
for (offset, fruit) in lastTwo.enumerated() {
    print(offset, fruit)
}
// 0 cherry
// 1 damson

// String indices are not numbers; indexed() gives the real ones.
let word = "hello"
if let (i, _) = word.indexed().first(where: { $0.element == "l" }) {
    print(word[i...]) // llo
}

// Changes between neighbours.
let prices = [100, 104, 101, 110, 110]
let changes = prices.adjacentPairs().map { $1 - $0 }
print(changes) // [4, -3, 9, 0]

// Is it sorted? Every pair is in order.
print(prices.adjacentPairs().allSatisfy { $0 <= $1 }) // false
print([1, 2, 2, 5].adjacentPairs().allSatisfy { $0 <= $1 }) // true

// The distance travelled along a path of points.
let path = [(0.0, 0.0), (3.0, 4.0), (3.0, 10.0)]
let distance = path.adjacentPairs().map { a, b in
    ((b.0 - a.0) * (b.0 - a.0) + (b.1 - a.1) * (b.1 - a.1)).squareRoot()
}.reduce(0, +)
print(distance) // 11.0: 5 then 6

// TRY IT: find the biggest jump between neighbouring numbers in a list, and
// the index where it happens.
