// 004: Date arithmetic with a Calendar
//
// Adding 86400 seconds is not always "one day later": a day can be 23 or 25
// hours long when the clocks change. A Calendar adds days, months and years
// the way people mean them, and measures the gap between dates in the same
// units.
//
// Run: ./run 4

import Foundation

// Set up once, in a closure, so the functions below can share it.
let calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar
}()

func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
    calendar.date(from: DateComponents(year: year, month: month, day: day))!
}

let jan31 = day(2026, 1, 31)

// One month after 31 January: there is no 31 February, so it clamps.
let nextMonth = calendar.date(byAdding: .month, value: 1, to: jan31)!
print(nextMonth) // 2026-02-28 00:00:00 +0000

let lastWeek = calendar.date(byAdding: .day, value: -7, to: jan31)!
print(lastWeek) // 2026-01-24 00:00:00 +0000

// The gap between two dates, in the units you ask for.
let gap = calendar.dateComponents([.month, .day], from: day(2026, 1, 15), to: day(2026, 3, 20))
print(gap.month!, gap.day!) // 2 5

let days = calendar.dateComponents([.day], from: day(2026, 1, 1), to: day(2027, 1, 1)).day!
print(days) // 365

// Midnight at the start of the day that holds a date.
let afternoon = calendar.date(byAdding: .hour, value: 15, to: jan31)!
print(calendar.startOfDay(for: afternoon)) // 2026-01-31 00:00:00 +0000
print(calendar.isDate(afternoon, inSameDayAs: jan31)) // true

// Where the clocks change, a calendar day and 86400 seconds differ.
var london = Calendar(identifier: .gregorian)
london.timeZone = TimeZone(identifier: "Europe/London")!
let beforeChange = london.date(from: DateComponents(year: 2026, month: 3, day: 28, hour: 12))!
let calendarDay = london.date(byAdding: .day, value: 1, to: beforeChange)!
print(calendarDay.timeIntervalSince(beforeChange) / 3600) // 23.0: the clocks went forward

// TRY IT: count the days from today until 1 January next year.
