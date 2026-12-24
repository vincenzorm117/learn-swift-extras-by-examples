// 132: Chunks and windows
//
// `import Algorithms` adds sequence and collection methods from Apple's
// swift-algorithms package. chunks(ofCount:) cuts a collection into pieces of
// a set size; windows(ofCount:) slides a window along it, one step at a time.
// chunked(by:) and chunked(on:) cut wherever the elements change. They return
// slices that share the original's storage, not copies.
//
// Run: ./run 132

import Algorithms

let numbers = Array(1...10)

// Pieces of three; the last one is shorter if it has to be.
for chunk in numbers.chunks(ofCount: 3) {
    print(Array(chunk))
}
// [1, 2, 3]  [4, 5, 6]  [7, 8, 9]  [10]

// Into a set number of pieces, as even as possible.
print(numbers.evenlyChunked(in: 3).map(Array.init)) // [[1, 2, 3, 4], [5, 6, 7], [8, 9, 10]]

// Every run of three neighbours: 1 2 3, then 2 3 4, and so on.
let temperatures = [12.0, 15, 11, 18, 20, 17]
let averages = temperatures.windows(ofCount: 3).map { window in
    window.reduce(0, +) / Double(window.count)
}
print(averages) // [12.666666666666666, 14.666666666666666, 16.333333333333332, 18.333333333333332]

// Cut where a rule between neighbours stops holding: here, runs going up.
let readings = [1, 3, 5, 2, 4, 1, 6]
print(readings.chunked(by: <).map(Array.init)) // [[1, 3, 5], [2, 4], [1, 6]]

// Cut where a property changes, and get the property with each piece.
let words = ["apple", "avocado", "banana", "blueberry", "cherry", "apricot"]
for (letter, group) in words.chunked(on: \.first!) {
    print(letter, Array(group))
}
// a ["apple", "avocado"]
// b ["banana", "blueberry"]
// c ["cherry"]
// a ["apricot"]   (only neighbours are grouped)

// Chunks are slices of the original, so they keep its indices.
let second = numbers.chunks(ofCount: 3).dropFirst().first!
print(second.startIndex) // 3, not 0

// TRY IT: split a string of 12 characters into groups of 4 joined by
// dashes, like "ABCD-EFGH-IJKL".
