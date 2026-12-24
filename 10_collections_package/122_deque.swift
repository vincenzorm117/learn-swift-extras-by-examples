// 122: Deque: a double-ended queue
//
// `import Collections` brings in the types of Apple's swift-collections
// package. Deque is like an array, but adding or removing at the front is as
// fast as at the back. An Array has to shift every element to insert at index
// 0; a Deque does not. Use it for queues, undo histories and sliding buffers.
//
// Run: ./run 122

import Collections

var queue: Deque = ["b", "c"]
queue.append("d")     // at the back, like an array
queue.prepend("a")    // at the front, quickly
print(queue)          // ["a", "b", "c", "d"]

print(queue.popFirst() ?? "-") // a
print(queue.popLast() ?? "-")  // d
print(queue)                   // ["b", "c"]

// It is a full RandomAccessCollection: indexing, slicing, map, sort...
print(queue[0], queue.count) // b 2
queue.append(contentsOf: ["x", "y"])
queue.prepend(contentsOf: ["1", "2"])
print(queue)                    // ["1", "2", "b", "c", "x", "y"]
print(queue.map { $0.uppercased() }) // ["1", "2", "B", "C", "X", "Y"]

// A queue of jobs: take from the front, add to the back.
var jobs: Deque = ["wash", "dry", "fold"]
while let job = jobs.popFirst() {
    print("doing \(job)")
    if job == "wash" { jobs.append("iron") } // new work goes to the back
}
// doing wash, doing dry, doing fold, doing iron

// A history that keeps only the last three entries.
var history = Deque<Int>()
for page in 1...5 {
    history.append(page)
    if history.count > 3 { history.removeFirst() }
}
print(history) // [3, 4, 5]

// Arrays have no prepend. insert(_:at: 0) does the job, but it moves every
// element along, which is slow for long arrays.
// var list = [1, 2]; list.prepend(0) // ERROR: value of type '[Int]' has no member 'prepend'

// TRY IT: use a Deque to check whether a word is a palindrome, by comparing
// popFirst() and popLast() until it is empty.
