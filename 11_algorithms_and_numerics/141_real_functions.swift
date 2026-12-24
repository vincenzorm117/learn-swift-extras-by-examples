// 141: Maths functions for any floating-point type: Real
//
// swift-numerics' RealModule gives every floating-point type the maths
// functions as static methods: Double.exp(x), Float.sin(x), and so on. They
// work the same on every platform, without Foundation. The Real protocol
// ties them together, so you can write a function once for Float, Double and
// Float16. Some, like log(onePlus:), stay accurate where the obvious formula
// does not.
//
// Run: ./run 141

import Foundation // only for String(format:), to print a few digits
import RealModule

func show(_ x: Double) -> String { String(format: "%.6f", x) }

print(show(Double.exp(1)))          // 2.718282
print(show(Double.log(100)))        // 4.605170: the natural log
print(show(Double.pow(2, 0.5)))     // 1.414214
print(show(Double.root(27, 3)))     // 3.000000: the cube root
print(show(Double.hypot(3, 4)))     // 5.000000: the long side of a right triangle
print(show(Double.sin(.pi / 6)))    // 0.500000
print(show(Double.gamma(5)))        // 24.000000: gamma(n) is (n-1)!
print(show(Double.erf(1)))          // 0.842701: used for the normal distribution

// Written once, for any Real type.
func sigmoid<T: Real>(_ x: T) -> T {
    1 / (1 + .exp(-x))
}
print(sigmoid(0.0))           // 0.5, as a Double
print(sigmoid(Float(2)))      // 0.880797, as a Float

// Accuracy near zero: log(1 + x) loses the digits of a tiny x when 1 + x is
// rounded. log(onePlus:) does not.
let tiny = 1e-17
print(Double.log(1 + tiny))       // 0.0: 1 + 1e-17 rounds to exactly 1
print(Double.log(onePlus: tiny))  // 1e-17, correct
print(Double.expMinusOne(tiny))   // 1e-17, where exp(tiny) - 1 would give 0

// Compound interest: 5% a year for 10 years, both ways.
print(show(Double.pow(1.05, 10)))                       // 1.628895
print(show(Double.exp(10 * Double.log(onePlus: 0.05)))) // 1.628895

// The functions are static, on the type, not methods on a value.
// let e = (1.0).exp() // ERROR: static member 'exp' cannot be used on instance of type 'Double'

// TRY IT: write a generic function `distance<T: Real>` between two points
// using hypot, and call it with Float and with Double.
