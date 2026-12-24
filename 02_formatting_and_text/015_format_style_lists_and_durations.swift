// 015: Formatting lists and durations
//
// Joining names with commas is easy, but "a, b, and c" or "a, b o c" depends
// on the language. The list style does it properly. A Duration, the standard
// library's type for an amount of time, can be shown as a clock ("1:02:05")
// or in words ("1 hour, 2 minutes").
//
// Run: ./run 15

import Foundation

let us = Locale(identifier: "en_US")
let names = ["Ana", "Ben", "Chloe"]

print(names.formatted(.list(type: .and).locale(us))) // Ana, Ben, and Chloe
print(names.formatted(.list(type: .or).locale(us))) // Ana, Ben, or Chloe
print(names.formatted(.list(type: .and).locale(Locale(identifier: "es_ES")))) // Ana, Ben y Chloe
print(["Ana", "Ben"].formatted(.list(type: .and).locale(us))) // Ana and Ben

// The members can be formatted too.
print([3, 1_000, 25].formatted(.list(memberStyle: .number.locale(us), type: .and).locale(us))) // 3, 1,000, and 25

// Durations.
let lap: Duration = .seconds(3725)
print(lap.formatted(.time(pattern: .hourMinuteSecond).locale(us))) // 1:02:05
print(lap.formatted(.time(pattern: .minuteSecond).locale(us))) // 62:05
print(lap.formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide).locale(us))) // 1 hour, 2 minutes, 5 seconds
print(lap.formatted(.units(allowed: [.hours, .minutes], width: .abbreviated).locale(us))) // 1 hr, 2 min

// Fractions of a second.
let sprint: Duration = .milliseconds(9_580)
print(sprint.formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2, fractionalSecondsLength: 2)).locale(us))) // 00:09.58

// TRY IT: show 90 minutes as "1 hour, 30 minutes".
