// 003: Calendar components
//
// People think in years, months, days and hours, not in seconds. A Calendar
// turns a Date into those parts, called DateComponents, and back again. The
// answer depends on the calendar's time zone, so these examples pin it to UTC
// to give the same output everywhere.
//
// Run: ./run 3

import Foundation

var calendar = Calendar(identifier: .gregorian)
calendar.timeZone = TimeZone(identifier: "UTC")!
calendar.locale = Locale(identifier: "en_US") // for the names of days and months

// From parts to a Date. The result is optional: not every set of parts is a
// real moment.
let parts = DateComponents(year: 2026, month: 7, day: 14, hour: 9, minute: 30)
let date = calendar.date(from: parts)!
print(date) // 2026-07-14 09:30:00 +0000

// From a Date back to parts, one at a time...
print(calendar.component(.year, from: date)) // 2026
print(calendar.component(.weekday, from: date)) // 3: Sunday is 1, so this is a Tuesday

// ...or several at once. Parts you did not ask for are nil.
let picked = calendar.dateComponents([.month, .day, .hour], from: date)
print(picked.month!, picked.day!, picked.hour!) // 7 14 9
print(picked.year as Any) // nil

// The calendar can also name things.
print(calendar.weekdaySymbols[3 - 1]) // Tuesday
print(calendar.monthSymbols[7 - 1]) // July

// Parts that are too large roll over into the next unit.
let overflow = calendar.date(from: DateComponents(year: 2026, month: 12, day: 32))!
print(overflow) // 2027-01-01 00:00:00 +0000

// TRY IT: find which day of the week you were born on.
