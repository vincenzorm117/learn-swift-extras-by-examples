// Quiz 1: Foundation basics (lessons 001-012)
//
// Replace each todo() with your own code, then run: ./quiz 1
// Check just one challenge, such as number 3: ./quiz 1 3
// Worked answers: quiz_answers.swift, next to this file

import Foundation
import QuizSupport // todo(), check() and expect()

// 1. Return the number of seconds in the given number of days. (Lesson 002)
func seconds(inDays days: Int) -> TimeInterval {
    todo()
}

// 2. Return the number of hours from `start` to `end`. It is negative when
// `end` comes first. (Lesson 002)
func hours(from start: Date, to end: Date) -> Double {
    todo()
}

// 3. Return midnight UTC at the start of the given day. Use a Calendar with
// its time zone set to UTC. (Lesson 003)
func utcDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
    todo()
}

// 4. Return the weekday of the date in UTC, where Sunday is 1 and Saturday is
// 7. (Lesson 003)
func weekday(of date: Date) -> Int {
    todo()
}

// 5. Return the English name of the month, such as "March", for a month
// number from 1 to 12. (Lesson 003)
func monthName(_ month: Int) -> String {
    todo()
}

// 6. Return the date the given number of months later, working in UTC.
// (Lesson 004)
func adding(months: Int, to date: Date) -> Date {
    todo()
}

// 7. Return the number of whole days from `start` to `end`, working in UTC.
// (Lesson 004)
func days(from start: Date, to end: Date) -> Int {
    todo()
}

// 8. Is the year a leap year? Ask a Calendar how many days February has.
// (Lesson 004)
func isLeapYear(_ year: Int) -> Bool {
    todo()
}

// 9. Return the zone's offset from UTC at that moment, in hours, or nil if
// there is no zone with that identifier. (Lesson 005)
func utcOffset(_ zoneID: String, at date: Date) -> Double? {
    todo()
}

// 10. Return the hour (0 to 23) that a clock in the given zone shows at that
// moment. (Lesson 005)
func localHour(of date: Date, in zoneID: String) -> Int {
    todo()
}

// 11. Return the currency code for a locale identifier, such as "JPY" for
// "ja_JP". (Lesson 006)
func currencyCode(for localeID: String) -> String? {
    todo()
}

// 12. Is the text a valid UUID? (Lesson 007)
func isUUID(_ text: String) -> Bool {
    todo()
}

// 13. Return the URL https://example.com/search with the query item `q` set
// to the given text, correctly escaped. (Lesson 008)
func searchURL(for text: String) -> String {
    todo()
}

// 14. Return the value of the named query item in the URL, or nil if it is
// not there. (Lesson 008)
func queryValue(_ name: String, in url: String) -> String? {
    todo()
}

// 15. Return the number of bytes the text takes in UTF-8. (Lesson 009)
func utf8ByteCount(_ text: String) -> Int {
    todo()
}

// 16. Turn UTF-8 bytes into text, or return nil if they are not valid UTF-8.
// (Lesson 009)
func text(fromBytes bytes: [UInt8]) -> String? {
    todo()
}

// 17. Return the base64 form of the text's UTF-8 bytes. (Lesson 010)
func base64(_ text: String) -> String {
    todo()
}

// 18. Return the bytes as lower-case hex, two digits per byte. (Lesson 010)
func hex(_ bytes: [UInt8]) -> String {
    todo()
}

// 19. Convert kilometres to miles with Measurement. (Lesson 011)
func miles(fromKilometers km: Double) -> Double {
    todo()
}

// 20. Add up the lengths and return the total in metres. (Lesson 011)
func totalMeters(_ lengths: [Measurement<UnitLength>]) -> Double {
    todo()
}

// 21. Add up prices written as text, such as "19.99", exactly. Return nil if
// any of them is not a number. (Lesson 012)
func total(ofPrices prices: [String]) -> Decimal? {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

// Dates used below: 1_767_225_600 is 2026-01-01, 1_783_987_200 is 2026-07-14
// and 1_769_817_600 is 2026-01-31, each at midnight UTC.

check(1, "seconds") {
    expect(seconds(inDays: 1), 86_400)
    expect(seconds(inDays: 7), 604_800)
}

check(2, "hours") {
    expect(hours(from: Date(timeIntervalSince1970: 1_767_225_600), to: Date(timeIntervalSince1970: 1_767_225_600) + 5400), 1.5)
    expect(hours(from: Date(timeIntervalSince1970: 1_767_225_600) + 7200, to: Date(timeIntervalSince1970: 1_767_225_600)), -2)
}

check(3, "utcDate") {
    expect(utcDate(2026, 1, 1), Date(timeIntervalSince1970: 1_767_225_600))
    expect(utcDate(2026, 7, 14), Date(timeIntervalSince1970: 1_783_987_200))
}

check(4, "weekday") {
    expect(weekday(of: Date(timeIntervalSince1970: 1_767_225_600)), 5) // a Thursday
    expect(weekday(of: Date(timeIntervalSince1970: 1_783_987_200)), 3) // a Tuesday
}

check(5, "monthName") {
    expect(monthName(1), "January")
    expect(monthName(12), "December")
}

check(6, "adding") {
    expect(adding(months: 6, to: Date(timeIntervalSince1970: 1_767_225_600)), Date(timeIntervalSince1970: 1_782_864_000)) // 2026-07-01
    expect(adding(months: 1, to: Date(timeIntervalSince1970: 1_769_817_600)), Date(timeIntervalSince1970: 1_772_236_800)) // 2026-02-28
}

check(7, "days") {
    expect(days(from: Date(timeIntervalSince1970: 1_767_225_600), to: Date(timeIntervalSince1970: 1_783_987_200)), 194)
    expect(days(from: Date(timeIntervalSince1970: 1_783_987_200), to: Date(timeIntervalSince1970: 1_767_225_600)), -194)
}

check(8, "isLeapYear") {
    expect(isLeapYear(2024), true)
    expect(isLeapYear(2026), false)
    expect(isLeapYear(1900), false)
    expect(isLeapYear(2000), true)
}

check(9, "utcOffset") {
    expect(utcOffset("Asia/Tokyo", at: Date(timeIntervalSince1970: 1_767_225_600)), 9)
    expect(utcOffset("America/New_York", at: Date(timeIntervalSince1970: 1_767_225_600)), -5)
    expect(utcOffset("America/New_York", at: Date(timeIntervalSince1970: 1_783_987_200)), -4)
    expect(utcOffset("Nowhere/Special", at: Date(timeIntervalSince1970: 1_767_225_600)), nil)
}

check(10, "localHour") {
    expect(localHour(of: Date(timeIntervalSince1970: 1_767_225_600), in: "UTC"), 0)
    expect(localHour(of: Date(timeIntervalSince1970: 1_767_225_600), in: "Asia/Kolkata"), 5)
    expect(localHour(of: Date(timeIntervalSince1970: 1_783_987_200), in: "America/Los_Angeles"), 17)
}

check(11, "currencyCode") {
    expect(currencyCode(for: "ja_JP"), "JPY")
    expect(currencyCode(for: "en_GB"), "GBP")
}

check(12, "isUUID") {
    expect(isUUID("E621E1F8-C36C-495A-93FC-0C247A3E6E5F"), true)
    expect(isUUID("E621E1F8"), false)
}

check(13, "searchURL") {
    expect(searchURL(for: "swift"), "https://example.com/search?q=swift")
    expect(searchURL(for: "a & b"), "https://example.com/search?q=a%20%26%20b")
}

check(14, "queryValue") {
    expect(queryValue("size", in: "https://shop.example/item?color=red&size=M"), "M")
    expect(queryValue("q", in: "https://example.com/search?q=a%20%26%20b"), "a & b")
    expect(queryValue("page", in: "https://example.com/search?q=x"), nil)
}

check(15, "utf8ByteCount") {
    expect(utf8ByteCount("abc"), 3)
    expect(utf8ByteCount("café"), 5)
}

check(16, "text") {
    expect(text(fromBytes: [72, 105]), "Hi")
    expect(text(fromBytes: [72, 0xFF]), nil)
}

check(17, "base64") {
    expect(base64("Swift!"), "U3dpZnQh")
    expect(base64("Hi"), "SGk=")
}

check(18, "hex") {
    expect(hex([0, 10, 255]), "000aff")
    expect(hex([]), "")
}

check(19, "miles") {
    expect(miles(fromKilometers: 42.195), 26.219, within: 0.001)
}

check(20, "totalMeters") {
    let lengths = [
        Measurement(value: 1, unit: UnitLength.kilometers),
        Measurement(value: 250, unit: UnitLength.meters),
        Measurement(value: 50, unit: UnitLength.centimeters),
    ]
    expect(totalMeters(lengths), 1250.5, within: 0.000001)
    expect(totalMeters([]), 0, within: 0.000001)
}

check(21, "total") {
    expect(total(ofPrices: ["0.10", "0.20"]), Decimal(string: "0.3")!)
    expect(total(ofPrices: ["19.99", "5.01", "0.01"]), Decimal(string: "25.01")!)
    expect(total(ofPrices: ["1", "one"]), nil)
}

finish()
