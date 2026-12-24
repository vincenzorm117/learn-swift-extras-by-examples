// 143: Comparing floating-point numbers: isApproximatelyEqual
//
// Floating-point arithmetic rounds, so 0.1 + 0.2 is not exactly 0.3, and ==
// is the wrong test. isApproximatelyEqual(to:) says whether two numbers are
// close relative to their size: by default, they share about half their
// digits. Near zero, "relative" means nothing, so give an absoluteTolerance
// there instead.
//
// Run: ./run 143

import RealModule

let sum = 0.1 + 0.2
print(sum)                              // 0.30000000000000004
print(sum == 0.3)                       // false
print(sum.isApproximatelyEqual(to: 0.3)) // true

// Relative: the allowed difference grows with the numbers.
let big = 1_000_000.0
print(big.isApproximatelyEqual(to: big + 0.0001))  // true: tiny compared with a million
print((1.0).isApproximatelyEqual(to: 1.0001))      // false: too far apart for the default
print((1.0).isApproximatelyEqual(to: 1.0001, relativeTolerance: 0.001)) // true: within 0.1%

// Near zero, relative tolerance fails: sin(π) should be 0 but is about 1e-16,
// and no small number is "close relative to" 0.
let nearlyZero = Double.sin(.pi)
print(nearlyZero)                                  // 1.2246467991473532e-16
print(nearlyZero.isApproximatelyEqual(to: 0))      // false
print(nearlyZero.isApproximatelyEqual(to: 0, absoluteTolerance: 1e-12)) // true

// Adding a small step many times drifts a little.
var total = 0.0
for _ in 1...10 { total += 0.1 }
print(total == 1.0, total.isApproximatelyEqual(to: 1.0)) // false true

// The tolerance is a fraction of the size, so it must be a sensible one.
// print(sum.isApproximatelyEqual(to: 0.3, relativeTolerance: 2)) // a debug build stops: "relativeTolerance should be non-negative and <= 1"

// TRY IT: write a test-like function that checks the square root of every
// number from 1 to 100, squared, is approximately the number again.
