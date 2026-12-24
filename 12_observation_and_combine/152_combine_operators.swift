// 152: Operators: changing what a publisher sends
//
// An operator is a method on a publisher that returns a new publisher. Many
// share their names with the sequence methods you know: map, filter,
// compactMap, reduce. Others make sense only over time: scan sends a running
// total, removeDuplicates drops repeats in a row, collect gathers values.
//
// Run: ./run 152

import Combine

func show<P: Publisher>(_ label: String, _ publisher: P) where P.Failure == Never {
    var values: [String] = []
    _ = publisher.sink { values.append("\($0)") }
    print(label, values.joined(separator: " "))
}

let numbers = [3, 1, 4, 1, 5, 9, 2, 6].publisher

show("map:", numbers.map { $0 * 10 })           // map: 30 10 40 10 50 90 20 60
show("filter:", numbers.filter { $0.isMultiple(of: 2) }) // filter: 4 2 6
show("scan:", numbers.scan(0, +))               // scan: 3 4 8 9 14 23 25 31
show("reduce:", numbers.reduce(0, +))           // reduce: 31 (one value, at the end)
show("prefix:", numbers.prefix(3))              // prefix: 3 1 4
show("first:", numbers.first { $0 > 4 })        // first: 5
show("collect:", numbers.collect(3))            // collect: [3, 1, 4] [1, 5, 9] [2, 6]

let words = ["1", "two", "3", "3", "3", "four", "5"].publisher
show("compactMap:", words.compactMap { Int($0) })                // compactMap: 1 3 3 3 5
show("no repeats:", words.compactMap { Int($0) }.removeDuplicates()) // no repeats: 1 3 5

// Operators chain, each one feeding the next.
let report = numbers
    .filter { $0 > 2 }
    .map { "<\($0)>" }
    .collect()
    .map { $0.joined() }
show("chain:", report) // chain: <3><4><5><9><6>

// TRY IT: use dropFirst(2) and count() on `numbers`. What does each send?
