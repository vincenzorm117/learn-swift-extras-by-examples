// 013: Formatting numbers
//
// `formatted()` turns a number into text for a person: with grouping
// separators, a set number of decimal places, as a percentage or as money.
// The result depends on the locale, so pin one with `.locale(...)` when the
// output must be the same everywhere. Without it, the user's own locale is
// used, which is what an app usually wants.
//
// Run: ./run 13

import Foundation

let us = Locale(identifier: "en_US")
let german = Locale(identifier: "de_DE")

let big = 1_234_567.891
print(big.formatted(.number.locale(us))) // 1,234,567.891
print(big.formatted(.number.locale(german))) // 1.234.567,891

// Decimal places, rounding and grouping.
print(big.formatted(.number.precision(.fractionLength(2)).locale(us))) // 1,234,567.89
print(big.formatted(.number.rounded(increment: 1000).locale(us))) // 1,235,000
print(big.formatted(.number.grouping(.never).locale(us))) // 1234567.891
print(7.formatted(.number.precision(.integerLength(3)).locale(us))) // 007
print(5.formatted(.number.sign(strategy: .always()).locale(us))) // +5

// Short forms for large numbers.
print(1_500_000.formatted(.number.notation(.compactName).locale(us))) // 1.5M

// Percentages: 1.0 is 100%.
print(0.256.formatted(.percent.locale(us))) // 25.6%
print(0.256.formatted(.percent.precision(.fractionLength(0)).locale(us))) // 26%

// Money: the currency code says which currency, the locale how to write it.
print(19.99.formatted(.currency(code: "USD").locale(us))) // $19.99
print(2000.formatted(.currency(code: "JPY").locale(us))) // ¥2,000: yen have no cents
print(Decimal(string: "1234.5")!.formatted(.currency(code: "EUR").locale(Locale(identifier: "en_IE")))) // €1,234.50

// A style is a value, so it can be made once and used many times.
let twoPlaces = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(2)).locale(us)
for value in [3.14159, 2.0, 1000.005] {
    print(value.formatted(twoPlaces)) // 3.14, then 2.00, then 1,000.00
}
// 1000.005 gave 1,000.00, not 1,000.01: as a Double it is stored as a tiny
// bit less than 1000.005, so it rounds down.

print(big.formatted()) // in your own locale, such as 1,234,567.891

// TRY IT: show 0.075 as a percentage with one decimal place.
