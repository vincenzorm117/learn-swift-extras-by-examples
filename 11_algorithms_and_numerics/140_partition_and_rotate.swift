// 140: Partitioning and rotating
//
// partitioned(by:) splits a collection in two, by a rule, keeping the order
// in each half. stablePartition(by:) does the same in place: the elements
// that match move to the end. partitioningIndex(where:) finds where the two
// halves meet in an already partitioned collection, quickly, like a binary
// search. rotate(toStartAt:) turns a collection so that a chosen element
// comes first.
//
// Run: ./run 140

import Algorithms

let numbers = [7, 2, 9, 4, 1, 8]

// Two arrays: those that do not match, then those that do.
let (odd, even) = numbers.partitioned(by: { $0.isMultiple(of: 2) })
print(odd, even) // [7, 9, 1] [2, 4, 8]

// In place, keeping the order on each side. It returns where the matching
// part starts.
var tasks = ["write", "DONE: shop", "call", "DONE: cook", "read"]
let firstDone = tasks.stablePartition(by: { $0.hasPrefix("DONE") })
print(tasks)          // ["write", "call", "read", "DONE: shop", "DONE: cook"]
print(tasks[firstDone...]) // ["DONE: shop", "DONE: cook"]

// For sorted data, every element after some point passes a test. Find that
// point by halving, not by looking at each element.
let sortedAges = [3, 9, 15, 17, 18, 21, 40, 65]
let firstAdult = sortedAges.partitioningIndex(where: { $0 >= 18 })
print(firstAdult, sortedAges[firstAdult...]) // 4 [18, 21, 40, 65]

// Rotate so that a chosen index comes first; the ones before it go to the end.
var days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
days.rotate(toStartAt: 6)
print(days) // ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]

// Rotate part of a collection only.
var queue = [1, 2, 3, 4, 5]
queue.rotate(subrange: 1..<4, toStartAt: 3) // within 2, 3, 4, start at the 4
print(queue) // [1, 4, 2, 3, 5]

// partitioned(by:) gives a pair, labelled falseElements and trueElements.
// let evens: [Int] = numbers.partitioned(by: { $0 > 2 }) // ERROR: cannot convert value of type '(falseElements: [Int], trueElements: [Int])' to specified type '[Int]'

// TRY IT: move every task containing "urgent" to the front of a list,
// keeping the order otherwise.
