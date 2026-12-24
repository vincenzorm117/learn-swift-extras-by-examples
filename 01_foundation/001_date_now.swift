// 001: The current moment: Date
//
// A Date is a single point in time, stored as a number of seconds since a
// fixed moment (1 January 2001, in UTC). It has no time zone and no calendar:
// those only matter when you show a date to a person, which later lessons do.
//
// Run: ./run 1

import Foundation

let now = Date()
print(now) // printed in UTC, such as 2026-12-24 16:40:00 +0000

let later = Date(timeIntervalSinceNow: 60)
print(later > now) // true: dates compare like numbers

print(now.timeIntervalSinceReferenceDate) // seconds since 2001
print(now.timeIntervalSince1970)          // seconds since 1970, the Unix epoch

let epoch = Date(timeIntervalSince1970: 0)
print(epoch) // 1970-01-01 00:00:00 +0000

// A Date is not a number, even though it holds one. You can add seconds to a
// Date (lesson 002), but adding two Dates means nothing.
// let sum = now + now // ERROR: cannot convert value of type 'Date' to expected argument type 'TimeInterval' (aka 'Double')

// TRY IT: make the Date for one billion seconds after 1970, and print it.
