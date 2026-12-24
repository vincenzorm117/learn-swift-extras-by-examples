// 014: Formatting dates
//
// Dates are shown in many ways: "7/14/2026", "14 July 2026", "Tuesday". A
// Date.FormatStyle says which parts to show; the locale decides their order
// and spelling, and the time zone decides the clock time. Here both are pinned
// so that the output is the same on every computer.
//
// Run: ./run 14

import Foundation

let us = Locale(identifier: "en_US")
let utc = TimeZone(identifier: "UTC")!
let date = Date(timeIntervalSince1970: 1_784_021_400) // 2026-07-14 09:30 UTC

// Ready-made lengths for the date and the time.
let short = Date.FormatStyle(date: .numeric, time: .omitted, locale: us, timeZone: utc)
print(date.formatted(short)) // 7/14/2026

let long = Date.FormatStyle(date: .complete, time: .shortened, locale: us, timeZone: utc)
print(date.formatted(long)) // Tuesday, July 14, 2026 at 9:30 AM
// (The space before "AM" is a narrow no-break space, U+202F, not a plain one.)

// Or pick the fields. Their order on the screen comes from the locale, not
// from the order you list them in.
var fields = Date.FormatStyle(locale: us, timeZone: utc)
fields = fields.year().month(.wide).day()
print(date.formatted(fields)) // July 14, 2026
print(date.formatted(fields.locale(Locale(identifier: "en_GB")))) // 14 July 2026
print(date.formatted(fields.locale(Locale(identifier: "de_DE")))) // 14. Juli 2026

let weekday = Date.FormatStyle(locale: us, timeZone: utc).weekday(.wide)
print(date.formatted(weekday)) // Tuesday

// The same moment, on a clock in Tokyo.
let tokyo = Date.FormatStyle(date: .omitted, time: .shortened, locale: us, timeZone: TimeZone(identifier: "Asia/Tokyo")!)
print(date.formatted(tokyo)) // 6:30 PM

// ISO 8601 is the standard form for machines: always UTC unless told
// otherwise, and the same in every locale.
print(date.formatted(.iso8601)) // 2026-07-14T09:30:00Z

print(date.formatted()) // your own locale and time zone, such as 14/07/2026, 10:30

// TRY IT: show the date as "Jul 14" in en_US.
