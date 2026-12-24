// 002: Time intervals
//
// A TimeInterval is just a Double holding a number of seconds. Adding one to a
// Date gives a later Date, and subtracting two Dates (with
// timeIntervalSince) gives the seconds between them. It knows nothing about
// days or months: for those, use a Calendar (lesson 004).
//
// Run: ./run 2

import Foundation

let start = Date(timeIntervalSince1970: 0)

let minute: TimeInterval = 60
let hour = 60 * minute
print(hour) // 3600.0: a TimeInterval is a Double

let later = start + 90 * minute
print(later) // 1970-01-01 01:30:00 +0000

let earlier = start.addingTimeInterval(-hour)
print(earlier) // 1969-12-31 23:00:00 +0000

// The gap between two dates, in seconds. It is negative when the argument is
// the later date.
print(later.timeIntervalSince(start)) // 5400.0
print(start.timeIntervalSince(later)) // -5400.0

// Since a TimeInterval is a Double, ordinary arithmetic turns it into other
// units.
let gap = later.timeIntervalSince(earlier)
print("\(gap / hour) hours") // 2.5 hours

// Timing a piece of work: take a Date before and after.
let before = Date()
var sum = 0
for n in 1...1_000_000 { sum += n }
let elapsed = Date().timeIntervalSince(before)
print(sum, elapsed < 10) // 500000500000 true (elapsed is a small fraction of a second)

// TRY IT: work out how many whole days are in one million seconds.
