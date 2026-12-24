// 017: Parsing text with format styles
//
// Most format styles also work backwards: they read text a person typed and
// give back a number or a Date. Parsing throws an error when the text does not
// fit, so bad input is never silently turned into 0. As with formatting, pin
// the locale: "1.234" is a thousand and more in Germany.
//
// Run: ./run 17

import Foundation

let us = Locale(identifier: "en_US")
let utc = TimeZone(identifier: "UTC")!

let amount = try Double("1,234.5", format: .number.locale(us))
print(amount) // 1234.5

let german = try Double("1.234,5", format: .number.locale(Locale(identifier: "de_DE")))
print(german) // 1234.5

let price = try Decimal("$19.99", format: .currency(code: "USD").locale(us))
print(price) // 19.99

let share = try Double("42%", format: .percent.locale(us))
print(share) // 0.42

// ISO 8601 text, as found in files and web APIs.
let stamp = try Date("2026-07-14T09:30:00Z", strategy: .iso8601)
print(stamp) // 2026-07-14 09:30:00 +0000

// Any other fixed layout: describe it field by field.
let layout = Date.ParseStrategy(
    format: "\(day: .twoDigits)/\(month: .twoDigits)/\(year: .defaultDigits)",
    locale: us,
    timeZone: utc
)
print(try Date("14/07/2026", strategy: layout)) // 2026-07-14 00:00:00 +0000

// Text that does not fit throws.
do {
    _ = try Int("twelve", format: .number.locale(us))
} catch {
    print("could not read it") // could not read it
}

// TRY IT: parse "€5,50" with the currency style for EUR in the de_DE locale.
