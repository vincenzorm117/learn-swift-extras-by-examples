// 145: Putting it together: a statistics pipeline
//
// This program makes up a month of website response times with a seeded
// generator, so the numbers are the same every run, and then describes them:
// mean, spread, median and percentiles, a histogram, a moving average, and
// the slowest days. It uses swift-numerics for the maths and the random
// numbers' shape, and swift-algorithms for slicing and picking.
//
// Run: ./run 145

import Algorithms
import Foundation // for String(format:)
import Numerics   // RealModule and ComplexModule together

struct SplitMix64: RandomNumberGenerator { // from lesson 144
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

// A normally distributed number (the bell curve), from two uniform ones: the
// Box-Muller method. Generic over Real, so it works for Float too.
func normal<T: Real & BinaryFloatingPoint>(mean: T, deviation: T, using rng: inout some RandomNumberGenerator) -> T
    where T.RawSignificand: FixedWidthInteger
{
    let u1 = T.random(in: T.ulpOfOne..<1, using: &rng) // never 0, so log is safe
    let u2 = T.random(in: 0..<1, using: &rng)
    return mean + deviation * T.sqrt(-2 * T.log(u1)) * T.cos(2 * .pi * u2)
}

func f(_ x: Double) -> String { String(format: "%.1f", x) }

// 1. The data: 30 days, 48 readings a day, in milliseconds.
var rng = SplitMix64(seed: 2026)
let readings: [Double] = (0..<30 * 48).map { _ in
    max(5, normal(mean: 120, deviation: 25, using: &rng))
}
print("readings:", readings.count) // readings: 1440

// 2. Centre and spread.
let mean = readings.reduce(0, +) / Double(readings.count)
let variance = readings.map { Double.pow($0 - mean, 2) }.reduce(0, +) / Double(readings.count - 1)
let deviation = Double.sqrt(variance)
print("mean", f(mean), "deviation", f(deviation)) // mean 118.9 deviation 24.6

// The sample should be close to the numbers it was made from.
print(mean.isApproximatelyEqual(to: 120, relativeTolerance: 0.02))     // true
print(deviation.isApproximatelyEqual(to: 25, relativeTolerance: 0.05)) // true

// 3. Median and percentiles, from one sort.
let sorted = readings.sorted()
func percentile(_ p: Double) -> Double {
    sorted[Int((p / 100 * Double(sorted.count - 1)).rounded())]
}
print("median", f(percentile(50)), "p90", f(percentile(90)), "p99", f(percentile(99)))
// median 119.2 p90 150.6 p99 178.5
if let (low, high) = readings.minAndMax() {
    print("range", f(low), "to", f(high)) // range 40.9 to 197.0
}

// 4. A histogram: buckets of 20 ms, by chunking the sorted values on their
// bucket.
for (bucket, values) in sorted.chunked(on: { Int($0) / 20 }) {
    let label = String(format: "%3d-%3d", bucket * 20, bucket * 20 + 19)
    print(label, String(repeating: "#", count: (values.count + 9) / 10)) // one # per 10
}
//  40- 59 ##
//  60- 79 ######
//  80- 99 ########################
// 100-119 ###########################################
// 120-139 ##########################################
// 140-159 #####################
// 160-179 #######
// 180-199 ##

// 5. Daily averages, then a 7-day moving average to smooth them.
let daily = readings.chunks(ofCount: 48).map { $0.reduce(0, +) / Double($0.count) }
let weekly = daily.windows(ofCount: 7).map { $0.reduce(0, +) / 7 }
print("days", daily.count, "moving averages", weekly.count) // days 30 moving averages 24
print(weekly.prefix(3).map(f)) // ["121.6", "121.5", "122.0"]

// 6. The three slowest days, by their average, with the day numbers.
let slowest = daily.indexed().max(count: 3, sortedBy: { $0.element < $1.element })
for (day, average) in slowest.reversed() {
    print("day \(day + 1): \(f(average)) ms")
}
// day 4: 125.0 ms
// day 12: 123.2 ms
// day 17: 122.9 ms

// 7. The biggest jump from one day to the next.
if let jump = daily.adjacentPairs().map({ abs($1 - $0) }).max() {
    print("largest day-to-day change:", f(jump), "ms") // largest day-to-day change: 12.5 ms
}

// TRY IT: add a few very slow readings (say 900 ms) on day 12, and see which
// numbers change a lot (mean, p99, the slowest days) and which barely move
// (median).
