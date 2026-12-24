// 142: Complex numbers
//
// ComplexModule (also part of `import Numerics`) adds Complex<Double>, a
// number with a real and an imaginary part. It has the usual arithmetic, a
// length and a phase (its polar form), and the maths functions such as exp
// and sqrt. Square roots of negative numbers and rotations in the plane are
// where it is most often needed.
//
// Run: ./run 142

import ComplexModule
import Foundation // for String(format:)

typealias C = Complex<Double>

let z = C(3, 4)            // 3 + 4i
print(z)                   // (3.0, 4.0)
print(z.real, z.imaginary) // 3.0 4.0
print(z.length)            // 5.0: the distance from 0
print(z.conjugate)         // (3.0, -4.0)

// i times i is -1.
print(C.i * C.i)           // (-1.0, 0.0)
print(z * C.i)             // (-4.0, 3.0): multiplying by i turns a quarter circle
print(z + C(1, 1), z / 2)  // (4.0, 5.0) (1.5, 2.0)

// The polar form: a length and an angle (in radians).
let w = C(length: 2, phase: .pi / 2)  // 2, pointing straight up
print(String(format: "%.3f %.3f", w.real, w.imaginary)) // 0.000 2.000
print(String(format: "%.4f", C(1, 1).phase))            // 0.7854: 45 degrees

// Square roots of negative numbers exist here.
print(C.sqrt(C(-4)))  // (0.0, 2.0): 2i

// Solve x² + 2x + 5 = 0, which has no real roots.
let (a, b, c) = (1.0, 2.0, 5.0)
let root = C.sqrt(C(b * b - 4 * a * c))
let x1 = (C(-b) + root) / C(2 * a)
let x2 = (C(-b) - root) / C(2 * a)
print(x1, x2) // (-1.0, 2.0) (-1.0, -2.0): -1 + 2i and -1 - 2i

// Euler's formula: e^(iπ) is -1, give or take rounding.
let e = C.exp(C(0, .pi))
print(String(format: "%.3f %.3f", e.real, e.imaginary)) // -1.000 0.000

// Complex numbers have no order, so < does not exist for them.
// print(C(1, 1) < C(2, 2)) // ERROR: referencing operator function '<' on 'Comparable' requires that 'C' (aka 'Complex<Double>') conform to 'Comparable'

// TRY IT: rotate the point (1, 0) by 30 degrees six times, by multiplying
// with C(length: 1, phase: .pi / 6). Where does it end up?
