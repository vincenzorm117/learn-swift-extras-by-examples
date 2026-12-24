// 125: Heap: always know the smallest (and largest)
//
// A Heap is a collection that keeps its elements partly sorted: just enough
// to find the smallest and the largest at once, and to remove either one
// quickly. Inserting is fast too. It is the tool for "always take the most
// urgent next" (a priority queue), when sorting everything would be waste.
//
// Run: ./run 125

import Collections

var heap: Heap = [7, 3, 9, 1, 5]
print(heap.min ?? 0, heap.max ?? 0) // 1 9
print(heap.count)                   // 5

heap.insert(0)
heap.insert(contentsOf: [8, 2])
print(heap.min ?? 0) // 0

// popMin and popMax remove and return; they give nil when the heap is empty.
print(heap.popMin() ?? 0) // 0
print(heap.popMax() ?? 0) // 9

// Popping again and again gives the elements in order.
var ascending: [Int] = []
while let next = heap.popMin() {
    ascending.append(next)
}
print(ascending) // [1, 2, 3, 5, 7, 8]

// The elements in storage order are available, but in no useful order.
let scores: Heap = [40, 10, 30, 20]
print(scores.unordered.sorted()) // [10, 20, 30, 40]: sort them yourself
// print(scores) only shows the count and a memory address.

// Any Comparable type works. Here, tasks ordered by priority.
struct Job: Comparable {
    let priority: Int
    let name: String
    static func < (a: Job, b: Job) -> Bool { a.priority < b.priority }
}

var jobs = Heap<Job>()
jobs.insert(Job(priority: 2, name: "reply to email"))
jobs.insert(Job(priority: 5, name: "fix the outage"))
jobs.insert(Job(priority: 1, name: "water plants"))
while let job = jobs.popMax() { // most urgent first
    print(job.priority, job.name)
}
// 5 fix the outage
// 2 reply to email
// 1 water plants

// A heap is not a sequence you can index or loop over directly.
// for n in scores { print(n) } // ERROR: for-in loop requires 'Heap<Int>' to conform to 'Sequence'

// TRY IT: keep only the three largest numbers from a long list, using a
// heap that never holds more than three (pop the min when it grows to four).
