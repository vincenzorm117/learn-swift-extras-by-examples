// 012: Decimal
//
// Double stores numbers in binary, so 0.1 is only close to one tenth, and
// small errors add up. Decimal stores base-10 digits, so amounts of money stay
// exact. Make one from text or whole numbers: a literal such as 0.1 goes
// through Double first and can bring the error with it.
//
// Run: ./run 12

import Foundation

print(0.1 + 0.2) // 0.30000000000000004
print(0.1 + 0.2 == 0.3) // false

let tenth = Decimal(string: "0.1")!
let fifth = Decimal(string: "0.2")!
print(tenth + fifth) // 0.3
print(tenth + fifth == Decimal(string: "0.3")!) // true

// Adding a cent a million times.
var doubleTotal = 0.0
var decimalTotal = Decimal(0)
let cent = Decimal(string: "0.01")!
for _ in 1...1_000_000 {
    doubleTotal += 0.01
    decimalTotal += cent
}
print(doubleTotal) // 10000.000000171856
print(decimalTotal) // 10000

// Whole numbers convert exactly.
let price = Decimal(1999) / 100
print(price) // 19.99
print(price * 3) // 59.97

// Rounding to a number of decimal places.
var exact = Decimal(10) / 3
var rounded = Decimal()
NSDecimalRound(&rounded, &exact, 2, .plain)
print(exact) // 3.3333333333333333333333333333333333333
print(rounded) // 3.33

// Text that is not a number gives nil.
print(Decimal(string: "ten") as Any) // nil

// TRY IT: work out 17.5% tax on a price of 49.99, rounded to two places.
