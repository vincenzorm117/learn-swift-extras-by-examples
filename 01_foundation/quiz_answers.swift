// Worked answers for quiz 1: Foundation basics
//
// There is often more than one good answer. If the checks pass, yours is fine.

// 1. Return the number of seconds in the given number of days. (Lesson 002)
func seconds(inDays days: Int) -> TimeInterval {
    TimeInterval(days) * 24 * 60 * 60
}

// 2. Return the number of hours from `start` to `end`. It is negative when
// `end` comes first. (Lesson 002)
func hours(from start: Date, to end: Date) -> Double {
    end.timeIntervalSince(start) / 3600
}

// 3. Return midnight UTC at the start of the given day. Use a Calendar with
// its time zone set to UTC. (Lesson 003)
func utcDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar.date(from: DateComponents(year: year, month: month, day: day))!
}

// 4. Return the weekday of the date in UTC, where Sunday is 1 and Saturday is
// 7. (Lesson 003)
func weekday(of date: Date) -> Int {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar.component(.weekday, from: date)
}

// 5. Return the English name of the month, such as "March", for a month
// number from 1 to 12. (Lesson 003)
func monthName(_ month: Int) -> String {
    var calendar = Calendar(identifier: .gregorian)
    calendar.locale = Locale(identifier: "en_US")
    return calendar.monthSymbols[month - 1]
}

// 6. Return the date the given number of months later, working in UTC.
// (Lesson 004)
func adding(months: Int, to date: Date) -> Date {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar.date(byAdding: .month, value: months, to: date)!
}

// 7. Return the number of whole days from `start` to `end`, working in UTC.
// (Lesson 004)
func days(from start: Date, to end: Date) -> Int {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "UTC")!
    return calendar.dateComponents([.day], from: start, to: end).day!
}

// 8. Is the year a leap year? Ask a Calendar how many days February has.
// (Lesson 004)
func isLeapYear(_ year: Int) -> Bool {
    let calendar = Calendar(identifier: .gregorian)
    let february = calendar.date(from: DateComponents(year: year, month: 2, day: 1))!
    return calendar.range(of: .day, in: .month, for: february)!.count == 29
}

// 9. Return the zone's offset from UTC at that moment, in hours, or nil if
// there is no zone with that identifier. (Lesson 005)
func utcOffset(_ zoneID: String, at date: Date) -> Double? {
    guard let zone = TimeZone(identifier: zoneID) else { return nil }
    return Double(zone.secondsFromGMT(for: date)) / 3600
}

// 10. Return the hour (0 to 23) that a clock in the given zone shows at that
// moment. (Lesson 005)
func localHour(of date: Date, in zoneID: String) -> Int {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: zoneID)!
    return calendar.component(.hour, from: date)
}

// 11. Return the currency code for a locale identifier, such as "JPY" for
// "ja_JP". (Lesson 006)
func currencyCode(for localeID: String) -> String? {
    Locale(identifier: localeID).currency?.identifier
}

// 12. Is the text a valid UUID? (Lesson 007)
func isUUID(_ text: String) -> Bool {
    UUID(uuidString: text) != nil
}

// 13. Return the URL https://example.com/search with the query item `q` set
// to the given text, correctly escaped. (Lesson 008)
func searchURL(for text: String) -> String {
    var parts = URLComponents()
    parts.scheme = "https"
    parts.host = "example.com"
    parts.path = "/search"
    parts.queryItems = [URLQueryItem(name: "q", value: text)]
    return parts.url!.absoluteString
}

// 14. Return the value of the named query item in the URL, or nil if it is
// not there. (Lesson 008)
func queryValue(_ name: String, in url: String) -> String? {
    URLComponents(string: url)?.queryItems?.first { $0.name == name }?.value
}

// 15. Return the number of bytes the text takes in UTF-8. (Lesson 009)
func utf8ByteCount(_ text: String) -> Int {
    Data(text.utf8).count
}

// 16. Turn UTF-8 bytes into text, or return nil if they are not valid UTF-8.
// (Lesson 009)
func text(fromBytes bytes: [UInt8]) -> String? {
    String(data: Data(bytes), encoding: .utf8)
}

// 17. Return the base64 form of the text's UTF-8 bytes. (Lesson 010)
func base64(_ text: String) -> String {
    Data(text.utf8).base64EncodedString()
}

// 18. Return the bytes as lower-case hex, two digits per byte. (Lesson 010)
func hex(_ bytes: [UInt8]) -> String {
    bytes.map { byte in
        let digits = String(byte, radix: 16)
        return digits.count == 1 ? "0" + digits : digits
    }.joined()
}

// 19. Convert kilometres to miles with Measurement. (Lesson 011)
func miles(fromKilometers km: Double) -> Double {
    Measurement(value: km, unit: UnitLength.kilometers).converted(to: .miles).value
}

// 20. Add up the lengths and return the total in metres. (Lesson 011)
func totalMeters(_ lengths: [Measurement<UnitLength>]) -> Double {
    lengths.reduce(Measurement(value: 0, unit: UnitLength.meters), +).converted(to: .meters).value
}

// 21. Add up prices written as text, such as "19.99", exactly. Return nil if
// any of them is not a number. (Lesson 012)
func total(ofPrices prices: [String]) -> Decimal? {
    var sum = Decimal(0)
    for price in prices {
        guard let value = Decimal(string: price) else { return nil }
        sum += value
    }
    return sum
}
