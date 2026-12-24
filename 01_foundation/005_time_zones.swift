// 005: Time zones
//
// A Date is the same moment everywhere; a time zone decides what the clock on
// the wall says at that moment. Use region names such as "Europe/Paris" rather
// than fixed offsets, because a region knows when its clocks change.
// TimeZone.current is the zone of the computer running the program.
//
// Run: ./run 5

import Foundation

let moment = Date(timeIntervalSince1970: 1_782_000_000)

let zones = ["UTC", "Europe/Paris", "America/New_York", "Asia/Tokyo", "Asia/Kolkata"]
for id in zones {
    let zone = TimeZone(identifier: id)!
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = zone
    let parts = calendar.dateComponents([.day, .hour, .minute], from: moment)
    let hours = Double(zone.secondsFromGMT(for: moment)) / 3600
    print(id, "day \(parts.day!) at \(parts.hour!):\(parts.minute!)", "offset \(hours)")
}
// UTC day 21 at 0:0 offset 0.0
// Europe/Paris day 21 at 2:0 offset 2.0
// America/New_York day 20 at 20:0 offset -4.0
// Asia/Tokyo day 21 at 9:0 offset 9.0
// Asia/Kolkata day 21 at 5:30 offset 5.5

// Daylight saving time: Paris is one hour ahead of UTC in winter, two in
// summer.
let paris = TimeZone(identifier: "Europe/Paris")!
let winter = Date(timeIntervalSince1970: 1_767_225_600) // 1 January 2026
print(paris.secondsFromGMT(for: winter) / 3600) // 1
print(paris.isDaylightSavingTime(for: moment)) // true

// An identifier that does not exist gives nil, not a crash.
print(TimeZone(identifier: "Mars/Olympus_Mons") as Any) // nil

print(TimeZone.current.identifier) // your own zone, such as Europe/London

// TRY IT: add "Australia/Sydney" to the list. Which day is it there?
