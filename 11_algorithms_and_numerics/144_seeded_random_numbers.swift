// 144: Random numbers you can repeat: a seeded generator
//
// The system's random numbers differ on every run, which is right for games
// and keys, but makes tests and simulations hard to repeat. Every random
// method also takes `using:` a generator of your own. Write one that starts
// from a seed, and the same seed gives the same numbers every time. (That is
// promised for next(). What random(in:), shuffled() and randomElement() make
// of those numbers is up to the library, and could change in a future Swift
// release.) This one
// is SplitMix64: a few lines, fast, and good enough for simulations, though
// not for anything secret.
//
// Run: ./run 144

import Algorithms

struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed
    }

    // The one requirement: return 64 random bits. Everything else (random
    // Ints in a range, Doubles, shuffling) is built on top of this.
    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15 // &+ wraps around instead of trapping
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
}

var rng = SplitMix64(seed: 42)
print(rng.next()) // 13679457532755275413

// Pass it with &: the generator changes as it is used.
let dice = (1...5).map { _ in Int.random(in: 1...6, using: &rng) }
print(dice) // [1, 2, 3, 1, 6]
print(Double.random(in: 0..<1, using: &rng)) // 0.29383672255373094
print([1, 2, 3, 4, 5].shuffled(using: &rng)) // [5, 3, 4, 2, 1]
print(["red", "green", "blue"].randomElement(using: &rng)!) // green

// swift-algorithms' samples take one too (lesson 137).
print(Array(1...100).randomSample(count: 3, using: &rng)) // [27, 33, 24]

// The same seed gives the same numbers again.
var first = SplitMix64(seed: 7)
var second = SplitMix64(seed: 7)
let a = (0..<3).map { _ in Int.random(in: 0..<100, using: &first) }
let b = (0..<3).map { _ in Int.random(in: 0..<100, using: &second) }
print(a, b, a == b) // [38, 1, 90] [38, 1, 90] true

// The generator is changed by each call, so it must be passed as inout.
// let roll = Int.random(in: 1...6, using: rng) // ERROR: passing value of type 'SplitMix64' to an inout parameter requires explicit '&'

// TRY IT: simulate 1,000 coin flips with seed 1 and count the heads. Run it
// twice: is the count the same? Then try seed 2.
