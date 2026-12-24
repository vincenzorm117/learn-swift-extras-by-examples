// 006: Locale
//
// A Locale describes a person's language and region, and so how they expect
// numbers, dates and currency to look. Locale.current is whatever the user
// chose, which is why output that depends on it differs between computers.
// Lessons that format text pin a locale, such as "en_US", to be repeatable.
//
// Run: ./run 6

import Foundation

let french = Locale(identifier: "fr_FR")
print(french.language.languageCode!) // fr
print(french.region!) // FR
print(french.currency!.identifier) // EUR
print(french.decimalSeparator!) // ,

let american = Locale(identifier: "en_US")
print(american.decimalSeparator!, american.currency!.identifier) // . USD
print(american.measurementSystem == .us) // true

// Locales can name languages and regions, in their own language.
print(american.localizedString(forRegionCode: "DE")!) // Germany
print(french.localizedString(forRegionCode: "DE")!) // Allemagne
print(french.localizedString(forLanguageCode: "ja")!) // japonais

// The calendar can change too.
let japan = Locale(identifier: "ja_JP@calendar=japanese")
print(japan.calendar.identifier) // japanese

// An unknown identifier still gives a Locale; it just has little in it.
print(Locale(identifier: "xx").region as Any) // nil

print(Locale.current.identifier) // yours, such as en_GB

// TRY IT: print the currency and decimal separator for "de_CH" (Swiss German).
