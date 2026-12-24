// 127: BitArray: a compact array of Bools
//
// BitArray is an array of Bool that uses one bit per element instead of one
// byte, so it is eight times smaller. It works like an array: index it,
// append, loop over it. Where a BitSet (lesson 126) answers "is 5 in the
// set?", a BitArray answers "what is at position 5?". Each converts to the
// other.
//
// Run: ./run 127

import Collections

var seats = BitArray(repeating: false, count: 8) // 8 seats, all free
seats[2] = true
seats[5] = true
print(seats.count)                       // 8
print(seats.filter { $0 }.count)         // 2 taken
print(seats.firstIndex(of: false) ?? -1) // 0, the first free seat

// It prints like a binary number: the last element comes first, on the left.
print(seats) // <00100100>

// The same text form works as a literal, highest index first.
let pattern: BitArray = "1100"
print(Array(pattern)) // [false, false, true, true]

seats.append(true)                  // a ninth seat, taken
seats.fill(in: 6..<8, with: true)   // seats 6 and 7 taken too
print(seats)                        // <111100100>
seats.toggleAll(in: 0..<2)          // flip seats 0 and 1
print(Array(seats.prefix(3)))       // [true, true, true]

// The bits of an integer, lowest bit first.
let bits = BitArray(bitPattern: UInt8(6)) // 6 is 110 in binary
print(bits, bits.count) // <00000110> 8
print(Int(truncatingIfNeeded: bits)) // 6, and back again

// To combine two of them, go through BitSet, which has set operations.
let morning: BitArray = [true, true, false, false]
let evening: BitArray = [false, true, true, false]
let both = BitSet(morning).intersection(BitSet(evening)) // indices of true bits
print(both) // [1]
let either = BitSet(morning).union(BitSet(evening))
print(either) // [0, 1, 2]

// A BitArray is a collection of Bool, so it cannot hold other values.
// seats.append(1) // ERROR: no exact matches in call to instance method 'append'

// TRY IT: build a BitArray of 30 days, true for every day that is a multiple
// of 7, and count the true ones.
