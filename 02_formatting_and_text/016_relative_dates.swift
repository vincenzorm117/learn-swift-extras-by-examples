// 016: Relative dates
//
// "3 days ago" and "in 2 hours" are often friendlier than a full date. The
// relative style describes a date by its distance from now. The anchored
// style turns that around: its anchor is the date being described, and you
// format the moment that counts as "now". Passing a fixed "now" gives output
// that does not change from run to run.
//
// Run: ./run 16

import Foundation

let us = Locale(identifier: "en_US")
let now = Date(timeIntervalSince1970: 1_784_021_400) // 2026-07-14 09:30 UTC, our pretend "now"
let hour: TimeInterval = 3600
let day = 24 * hour

func relative(_ date: Date, _ presentation: Date.AnchoredRelativeFormatStyle.Presentation = .numeric) -> String {
    let style = Date.AnchoredRelativeFormatStyle(anchor: date, presentation: presentation, locale: us)
    return now.formatted(style)
}

print(relative(now - 3 * day)) // 3 days ago
print(relative(now + 2 * hour)) // in 2 hours
print(relative(now - 90)) // 2 minutes ago: it rounds, in the largest unit that fits

// The named presentation uses words like "yesterday" where a language has
// them.
print(relative(now - day, .named)) // yesterday
print(relative(now + day, .named)) // tomorrow
print(relative(now + 7 * day, .named)) // next week

// Shorter units.
let short = Date.AnchoredRelativeFormatStyle(anchor: now - 5 * 60, unitsStyle: .abbreviated, locale: us)
print(now.formatted(short)) // 5 min. ago

// Against the real clock, which is what an app normally shows.
let fiveMinutesAgo = Date(timeIntervalSinceNow: -300)
print(fiveMinutesAgo.formatted(.relative(presentation: .numeric).locale(us))) // 5 minutes ago

// TRY IT: show now + 40 days with the named presentation. What unit does it
// pick?
