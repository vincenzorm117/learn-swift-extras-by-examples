// Worked answers for quiz 2: Formatting and text
//
// There is often more than one good answer. If the checks pass, yours is fine.

// 1. Format the number with grouping separators, such as "1,234,567".
// (Lesson 013)
func withCommas(_ n: Int) -> String {
    n.formatted(.number.locale(Locale(identifier: "en_US")))
}

// 2. Format the number with exactly two decimal places, such as "3.14".
// (Lesson 013)
func twoPlaces(_ x: Double) -> String {
    x.formatted(.number.precision(.fractionLength(2)).locale(Locale(identifier: "en_US")))
}

// 3. Format a fraction as a whole percentage: 0.256 gives "26%". (Lesson 013)
func percent(_ fraction: Double) -> String {
    fraction.formatted(.percent.precision(.fractionLength(0)).locale(Locale(identifier: "en_US")))
}

// 4. Format an amount as US dollars, such as "$1,299.50". (Lesson 013)
func dollars(_ amount: Decimal) -> String {
    amount.formatted(.currency(code: "USD").locale(Locale(identifier: "en_US")))
}

// 5. Format the date as it is written in the US, such as "7/14/2026".
// (Lesson 014)
func usDate(_ date: Date) -> String {
    let style = Date.FormatStyle(date: .numeric, time: .omitted, locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "UTC")!)
    return date.formatted(style)
}

// 6. Return the full name of the weekday, such as "Tuesday". (Lesson 014)
func weekdayName(_ date: Date) -> String {
    date.formatted(Date.FormatStyle(locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "UTC")!).weekday(.wide))
}

// 7. Return the date in ISO 8601 form, such as "2026-07-14T09:30:00Z".
// (Lesson 014)
func iso(_ date: Date) -> String {
    date.formatted(.iso8601)
}

// 8. Join the names as a list with "and": "Ana, Ben, and Chloe". (Lesson 015)
func andList(_ names: [String]) -> String {
    names.formatted(.list(type: .and).locale(Locale(identifier: "en_US")))
}

// 9. Show a number of seconds as a clock with hours: 3725 gives "1:02:05".
// (Lesson 015)
func clock(_ seconds: Int) -> String {
    Duration.seconds(seconds).formatted(.time(pattern: .hourMinuteSecond).locale(Locale(identifier: "en_US")))
}

// 10. Describe `date` relative to `now` in numeric form, such as "3 days ago"
// or "in 2 hours". (Lesson 016)
func relative(_ date: Date, now: Date) -> String {
    now.formatted(Date.AnchoredRelativeFormatStyle(anchor: date, locale: Locale(identifier: "en_US")))
}

// 11. Read an amount written with grouping, such as "1,234.5". Return nil if
// it cannot be read. (Lesson 017)
func amount(_ text: String) -> Double? {
    try? Double(text, format: .number.locale(Locale(identifier: "en_US")))
}

// 12. Read a date written day/month/year, such as "14/07/2026", as midnight
// UTC. Return nil if it cannot be read. (Lesson 017)
func dayMonthYear(_ text: String) -> Date? {
    let strategy = Date.ParseStrategy(
        format: "\(day: .twoDigits)/\(month: .twoDigits)/\(year: .defaultDigits)",
        locale: Locale(identifier: "en_US"),
        timeZone: TimeZone(identifier: "UTC")!
    )
    return try? Date(text, strategy: strategy)
}

// 13. Format a file size the way Finder does, such as "1.5 MB". (Lesson 018)
func fileSize(_ bytes: Int64) -> String {
    bytes.formatted(.byteCount(style: .file).locale(Locale(identifier: "en_US")))
}

// 14. Format a distance in kilometres for road use in the US, abbreviated,
// such as "3.1 mi". (Lesson 018)
func roadDistance(km: Double) -> String {
    Measurement(value: km, unit: UnitLength.kilometers)
        .formatted(.measurement(width: .abbreviated, usage: .road).locale(Locale(identifier: "en_US")))
}

// 15. Read the Markdown and return the URL of every link in it, in order.
// (Lesson 019)
func links(inMarkdown markdown: String) -> [String] {
    guard let text = try? AttributedString(markdown: markdown) else { return [] }
    return text.runs.compactMap { $0.link?.absoluteString }
}

// 16. Return every run of digits in the text, in order. (Lesson 020)
func numbers(in text: String) -> [String] {
    text.matches(of: /\d+/).map { String($0.output) }
}

// 17. Is the text a colour such as "#a1B2c3": a "#" and exactly six hex
// digits, and nothing else? (Lesson 020)
func isHexColor(_ text: String) -> Bool {
    text.wholeMatch(of: /#[0-9a-fA-F]{6}/) != nil
}

// 18. Split an email address such as "ada@example.com" into the part before
// "@" and the part after it. Return nil unless there is exactly one "@" with
// at least one character that is not "@" on each side. (Lesson 021)
func splitEmail(_ text: String) -> (user: String, domain: String)? {
    guard let match = text.wholeMatch(of: /([^@]+)@([^@]+)/) else { return nil }
    return (String(match.1), String(match.2))
}

// 19. Read a time such as "09:30" or "9:30", with one or two digits for the
// hour and two for the minutes, and return the minutes since midnight. Return
// nil if the text is not such a time, or the hour is above 23 or the minutes
// above 59. Use RegexBuilder with TryCapture. (Lessons 022 and 023)
func minutesSinceMidnight(_ text: String) -> Int? {
    let time = Regex {
        TryCapture {
            Repeat(.digit, 1...2)
        } transform: { hours in
            Int(hours).flatMap { $0 <= 23 ? $0 : nil }
        }
        ":"
        TryCapture {
            Repeat(.digit, count: 2)
        } transform: { minutes in
            Int(minutes).flatMap { $0 <= 59 ? $0 : nil }
        }
    }
    guard let match = text.wholeMatch(of: time) else { return nil }
    return match.1 * 60 + match.2
}

// 20. Add up every whole number in the text. Use a Capture with a transform.
// (Lesson 023)
func sumOfNumbers(in text: String) -> Int {
    let number = Regex {
        Capture {
            OneOrMore(.digit)
        } transform: { Int($0)! }
    }
    return text.matches(of: number).reduce(0) { $0 + $1.1 }
}

// 21. Replace every run of whitespace with a single space. (Lesson 024)
func collapseSpaces(_ text: String) -> String {
    text.replacing(/\s+/, with: " ")
}

// 22. Rewrite every date like "2026-07-14" in the text as "14/07/2026".
// (Lesson 024)
func britishDates(_ text: String) -> String {
    text.replacing(/(\d{4})-(\d{2})-(\d{2})/) { m in "\(m.3)/\(m.2)/\(m.1)" }
}

// 23. Sort file names the way Finder does: case ignored, and numbers inside
// names read as numbers. (Lesson 025)
func finderSorted(_ names: [String]) -> [String] {
    names.sorted { $0.localizedStandardCompare($1) == .orderedAscending }
}

// 24. Are the two texts the same when case and accents are ignored?
// (Lesson 025)
func looselyEqual(_ a: String, _ b: String) -> Bool {
    a.compare(b, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
}

// 25. Return "1 file copied", "2 files copied" and so on, using automatic
// grammar (inflect) to pick the form. (Lesson 026)
func filesCopied(_ n: Int) -> String {
    String(AttributedString(localized: "^[\(n) file](inflect: true) copied").characters)
}
