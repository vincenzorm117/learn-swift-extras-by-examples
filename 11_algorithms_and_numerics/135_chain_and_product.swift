// 135: chain and product
//
// chain(a, b) walks through one sequence and then the other, without making
// a new array. The two can be different types, as long as the elements are
// the same. product(a, b) pairs every element of a with every element of b:
// it replaces two nested loops.
//
// Run: ./run 135

import Algorithms

let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri"]
let weekend = ["Sat", "Sun"]

// One after the other, as one sequence: no copy made.
for day in chain(weekdays, weekend) {
    print(day, terminator: " ")
}
print() // Mon Tue Wed Thu Fri Sat Sun

// Different collection types work too: an array and a range.
print(Array(chain([0, 100], 1...3))) // [0, 100, 1, 2, 3]
print(chain(weekdays, weekend).count) // 7

// Every pairing: sizes times colours.
let sizes = ["S", "M"]
let colours = ["red", "blue", "green"]
for (size, colour) in product(sizes, colours) {
    print("\(size)-\(colour)", terminator: " ")
}
print() // S-red S-blue S-green M-red M-blue M-green

// The same as two nested loops, but it is a value you can count, filter
// and pass around.
let grid = product(0..<3, 0..<3)
print(grid.count) // 9
print(grid.filter { $0 == $1 }.map { "\($0),\($1)" }) // ["0,0", "1,1", "2,2"]

// chain needs both sides to hold the same type of element.
// let mixed = chain(weekdays, 1...3) // ERROR: cannot convert value of type '[String]' to expected argument type '[Int]'

// TRY IT: use product to list every square on a chessboard, a1 to h8, and
// print how many there are.
