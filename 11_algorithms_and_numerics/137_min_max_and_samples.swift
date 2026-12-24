// 137: The smallest few, the largest few, and random samples
//
// min(count:) and max(count:) return the k smallest or largest elements,
// sorted, without sorting everything: much faster for a few out of many.
// minAndMax() finds both ends in one pass. randomSample(count:) picks k
// elements at random, each equally likely; randomStableSample keeps them in
// their original order.
//
// Run: ./run 137

import Algorithms

let scores = [72, 95, 64, 88, 91, 55, 79, 100, 68]

print(scores.min(count: 3)) // [55, 64, 68]
print(scores.max(count: 3)) // [91, 95, 100]: also smallest first

// With your own order: the three shortest words.
let words = ["elephant", "cat", "giraffe", "ox", "zebra", "bee"]
print(words.min(count: 3, sortedBy: { $0.count < $1.count })) // ["ox", "cat", "bee"]

// Both ends at once, or nil for an empty collection.
if let (low, high) = scores.minAndMax() {
    print(low, high) // 55 100
}
print([Int]().minAndMax() == nil) // true

// Random picks change every run (lesson 144 shows how to repeat them).
let sample = scores.randomSample(count: 3)
print(sample.count, sample.allSatisfy(scores.contains)) // 3 true
print(scores.randomSample(count: 3)) // three scores, such as [88, 55, 100]

// The stable version keeps them in the order they had in scores.
print(scores.randomStableSample(count: 3)) // such as [95, 64, 79]

// Asking for more than there are gives them all.
print(scores.min(count: 20).count) // 9

// TRY IT: from a list of 1,000 random numbers, print the 5 largest. Compare
// with sorted().suffix(5).
