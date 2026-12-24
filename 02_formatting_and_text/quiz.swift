// Quiz 2: Formatting and text (lessons 013-026)
//
// Replace each todo() with your own code, then run: ./quiz 2
// Check just one challenge, such as number 3: ./quiz 2 3
// Worked answers: quiz_answers.swift, next to this file
//
// Every challenge that formats or parses uses the en_US locale, and every
// date uses the UTC time zone, so that the answers are the same everywhere.

import Foundation
import RegexBuilder
import QuizSupport // todo(), check() and expect()

// 1. Format the number with grouping separators, such as "1,234,567".
// (Lesson 013)
func withCommas(_ n: Int) -> String {
    todo()
}

// 2. Format the number with exactly two decimal places, such as "3.14".
// (Lesson 013)
func twoPlaces(_ x: Double) -> String {
    todo()
}

// 3. Format a fraction as a whole percentage: 0.256 gives "26%". (Lesson 013)
func percent(_ fraction: Double) -> String {
    todo()
}

// 4. Format an amount as US dollars, such as "$1,299.50". (Lesson 013)
func dollars(_ amount: Decimal) -> String {
    todo()
}

// 5. Format the date as it is written in the US, such as "7/14/2026".
// (Lesson 014)
func usDate(_ date: Date) -> String {
    todo()
}

// 6. Return the full name of the weekday, such as "Tuesday". (Lesson 014)
func weekdayName(_ date: Date) -> String {
    todo()
}

// 7. Return the date in ISO 8601 form, such as "2026-07-14T09:30:00Z".
// (Lesson 014)
func iso(_ date: Date) -> String {
    todo()
}

// 8. Join the names as a list with "and": "Ana, Ben, and Chloe". (Lesson 015)
func andList(_ names: [String]) -> String {
    todo()
}

// 9. Show a number of seconds as a clock with hours: 3725 gives "1:02:05".
// (Lesson 015)
func clock(_ seconds: Int) -> String {
    todo()
}

// 10. Describe `date` relative to `now` in numeric form, such as "3 days ago"
// or "in 2 hours". (Lesson 016)
func relative(_ date: Date, now: Date) -> String {
    todo()
}

// 11. Read an amount written with grouping, such as "1,234.5". Return nil if
// it cannot be read. (Lesson 017)
func amount(_ text: String) -> Double? {
    todo()
}

// 12. Read a date written day/month/year, such as "14/07/2026", as midnight
// UTC. Return nil if it cannot be read. (Lesson 017)
func dayMonthYear(_ text: String) -> Date? {
    todo()
}

// 13. Format a file size the way Finder does, such as "1.5 MB". (Lesson 018)
func fileSize(_ bytes: Int64) -> String {
    todo()
}

// 14. Format a distance in kilometres for road use in the US, abbreviated,
// such as "3.1 mi". (Lesson 018)
func roadDistance(km: Double) -> String {
    todo()
}

// 15. Read the Markdown and return the URL of every link in it, in order.
// (Lesson 019)
func links(inMarkdown markdown: String) -> [String] {
    todo()
}

// 16. Return every run of digits in the text, in order. (Lesson 020)
func numbers(in text: String) -> [String] {
    todo()
}

// 17. Is the text a colour such as "#a1B2c3": a "#" and exactly six hex
// digits, and nothing else? (Lesson 020)
func isHexColor(_ text: String) -> Bool {
    todo()
}

// 18. Split an email address such as "ada@example.com" into the part before
// "@" and the part after it. Return nil unless there is exactly one "@" with
// at least one character that is not "@" on each side. (Lesson 021)
func splitEmail(_ text: String) -> (user: String, domain: String)? {
    todo()
}

// 19. Read a time such as "09:30" or "9:30", with one or two digits for the
// hour and two for the minutes, and return the minutes since midnight. Return
// nil if the text is not such a time, or the hour is above 23 or the minutes
// above 59. Use RegexBuilder with TryCapture. (Lessons 022 and 023)
func minutesSinceMidnight(_ text: String) -> Int? {
    todo()
}

// 20. Add up every whole number in the text. Use a Capture with a transform.
// (Lesson 023)
func sumOfNumbers(in text: String) -> Int {
    todo()
}

// 21. Replace every run of whitespace with a single space. (Lesson 024)
func collapseSpaces(_ text: String) -> String {
    todo()
}

// 22. Rewrite every date like "2026-07-14" in the text as "14/07/2026".
// (Lesson 024)
func britishDates(_ text: String) -> String {
    todo()
}

// 23. Sort file names the way Finder does: case ignored, and numbers inside
// names read as numbers. (Lesson 025)
func finderSorted(_ names: [String]) -> [String] {
    todo()
}

// 24. Are the two texts the same when case and accents are ignored?
// (Lesson 025)
func looselyEqual(_ a: String, _ b: String) -> Bool {
    todo()
}

// 25. Return "1 file copied", "2 files copied" and so on, using automatic
// grammar (inflect) to pick the form. (Lesson 026)
func filesCopied(_ n: Int) -> String {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "withCommas") {
    expect(withCommas(1_234_567), "1,234,567")
    expect(withCommas(999), "999")
}

check(2, "twoPlaces") {
    expect(twoPlaces(3.14159), "3.14")
    expect(twoPlaces(2), "2.00")
}

check(3, "percent") {
    expect(percent(0.256), "26%")
    expect(percent(1), "100%")
}

check(4, "dollars") {
    expect(dollars(Decimal(string: "1299.5")!), "$1,299.50")
    expect(dollars(0), "$0.00")
}

check(5, "usDate") {
    expect(usDate(Date(timeIntervalSince1970: 1_784_021_400)), "7/14/2026")
    expect(usDate(Date(timeIntervalSince1970: 0)), "1/1/1970")
}

check(6, "weekdayName") {
    expect(weekdayName(Date(timeIntervalSince1970: 1_784_021_400)), "Tuesday")
    expect(weekdayName(Date(timeIntervalSince1970: 0)), "Thursday")
}

check(7, "iso") {
    expect(iso(Date(timeIntervalSince1970: 1_784_021_400)), "2026-07-14T09:30:00Z")
}

check(8, "andList") {
    expect(andList(["Ana", "Ben", "Chloe"]), "Ana, Ben, and Chloe")
    expect(andList(["Ana", "Ben"]), "Ana and Ben")
    expect(andList(["Ana"]), "Ana")
}

check(9, "clock") {
    expect(clock(3725), "1:02:05")
    expect(clock(59), "0:00:59")
}

check(10, "relative") {
    let now = Date(timeIntervalSince1970: 1_784_021_400)
    expect(relative(now - 3 * 86_400, now: now), "3 days ago")
    expect(relative(now + 7200, now: now), "in 2 hours")
}

check(11, "amount") {
    expect(amount("1,234.5"), 1234.5)
    expect(amount("12"), 12)
    expect(amount("twelve"), nil)
}

check(12, "dayMonthYear") {
    expect(dayMonthYear("14/07/2026"), Date(timeIntervalSince1970: 1_783_987_200))
    expect(dayMonthYear("tomorrow"), nil)
}

check(13, "fileSize") {
    expect(fileSize(1_500_000), "1.5 MB")
    expect(fileSize(512), "512 bytes")
}

check(14, "roadDistance") {
    expect(roadDistance(km: 5), "3.1 mi")
}

check(15, "links") {
    expect(links(inMarkdown: "See [one](https://a.example) and [two](https://b.example)."), ["https://a.example", "https://b.example"])
    expect(links(inMarkdown: "No links here."), [])
}

check(16, "numbers") {
    expect(numbers(in: "Order 66 shipped 2026-07-14"), ["66", "2026", "07", "14"])
    expect(numbers(in: "none"), [])
}

check(17, "isHexColor") {
    expect(isHexColor("#a1B2c3"), true)
    expect(isHexColor("#a1b2c"), false)
    expect(isHexColor("#a1b2c3d"), false)
    expect(isHexColor("a1b2c3"), false)
    expect(isHexColor("#g1b2c3"), false)
}

check(18, "splitEmail") {
    expect(splitEmail("ada@example.com")?.user, "ada")
    expect(splitEmail("ada@example.com")?.domain, "example.com")
    expect(splitEmail("ada@@example.com") == nil, true)
    expect(splitEmail("@example.com") == nil, true)
    expect(splitEmail("ada") == nil, true)
}

check(19, "minutesSinceMidnight") {
    expect(minutesSinceMidnight("09:30"), 570)
    expect(minutesSinceMidnight("9:30"), 570)
    expect(minutesSinceMidnight("23:59"), 1439)
    expect(minutesSinceMidnight("24:00"), nil)
    expect(minutesSinceMidnight("12:60"), nil)
    expect(minutesSinceMidnight("noon"), nil)
}

check(20, "sumOfNumbers") {
    expect(sumOfNumbers(in: "3 apples, 12 pears, 5 plums"), 20)
    expect(sumOfNumbers(in: "nothing"), 0)
}

check(21, "collapseSpaces") {
    expect(collapseSpaces("too    many \t spaces"), "too many spaces")
}

check(22, "britishDates") {
    expect(britishDates("Due 2026-07-14 and 2026-08-01."), "Due 14/07/2026 and 01/08/2026.")
    expect(britishDates("no dates"), "no dates")
}

check(23, "finderSorted") {
    expect(finderSorted(["file10", "File2", "file1", "file9"]), ["file1", "File2", "file9", "file10"])
}

check(24, "looselyEqual") {
    expect(looselyEqual("café", "CAFE"), true)
    expect(looselyEqual("Résumé", "resume"), true)
    expect(looselyEqual("cafe", "cafes"), false)
}

check(25, "filesCopied") {
    expect(filesCopied(1), "1 file copied")
    expect(filesCopied(3), "3 files copied")
}

finish()
