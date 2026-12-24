// 174: Measuring time: ContinuousClock and Duration
//
// To time code, use a clock, not Date: a Date can jump when the system time
// is changed. ContinuousClock always moves forward, also while the computer
// sleeps; SuspendingClock stops while it sleeps. clock.measure runs a closure
// and returns a Duration. Timings vary, so most lines print a kind of value.
//
// Run: ./run 174

import Foundation // for formatted()

let clock = ContinuousClock()

// measure times a closure.
let elapsed = clock.measure {
    var total = 0
    for n in 1...1_000_000 { total &+= n * n }
    _ = total
}
print(elapsed) // such as 0.004123 seconds
print(elapsed < .seconds(5)) // true

// Or take two instants and subtract them.
let start = clock.now
try await Task.sleep(for: .milliseconds(50))
let slept = clock.now - start
print(slept >= .milliseconds(50)) // true: a sleep lasts at least that long

// Durations do arithmetic and compare.
let lap: Duration = .milliseconds(1500)
print(lap * 2)                  // 3.0 seconds
print(lap / 3)                  // 0.5 seconds
print(lap + .seconds(1) > .seconds(2)) // true

// components splits a duration into whole seconds and attoseconds (10^-18 s).
let (seconds, attoseconds) = lap.components
print(seconds, attoseconds) // 1 500000000000000000

// formatted shows it to people.
print(lap.formatted(.units(allowed: [.seconds, .milliseconds]))) // 1 sec, 500 ms
print(Duration.seconds(125).formatted(.time(pattern: .minuteSecond))) // 2:05

// A deadline is an instant in the future.
let deadline = clock.now.advanced(by: .milliseconds(20))
try await clock.sleep(until: deadline)
print(clock.now >= deadline) // true

// Instants from different clocks cannot be mixed.
// let mixed = clock.now - SuspendingClock().now // ERROR: binary operator '-' cannot be applied to operands of type 'ContinuousClock.Instant' and 'SuspendingClock.Instant'

// TRY IT: time sorting a shuffled array of 100,000 numbers. Run it a few
// times. How much does the time change?
