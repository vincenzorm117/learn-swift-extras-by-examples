// 018: Formatting byte counts and measurements
//
// File sizes are shown as "1.5 MB", not 1500000. Measurements (lesson 011) are
// shown in the units the reader expects: the same distance is kilometres in
// France and miles in the United States, when you let the locale choose.
//
// Run: ./run 18

import Foundation

let us = Locale(identifier: "en_US")

// Byte counts. The .file style counts 1000 bytes to a kilobyte, as Finder
// does; .memory counts 1024.
let size: Int64 = 1_500_000
print(size.formatted(.byteCount(style: .file).locale(us))) // 1.5 MB
print(size.formatted(.byteCount(style: .memory).locale(us))) // 1.4 MB
print(Int64(512).formatted(.byteCount(style: .file).locale(us))) // 512 bytes
print(size.formatted(.byteCount(style: .file, allowedUnits: .kb).locale(us))) // 1,500 kB

// A Measurement in the units it already has...
let distance = Measurement(value: 5, unit: UnitLength.kilometers)
print(distance.formatted(.measurement(width: .wide, usage: .asProvided).locale(us))) // 5 kilometers
print(distance.formatted(.measurement(width: .abbreviated, usage: .asProvided).locale(us))) // 5 km

// ...or in the units the locale prefers for that use.
print(distance.formatted(.measurement(width: .abbreviated, usage: .road).locale(us))) // 3.1 mi
print(distance.formatted(.measurement(width: .abbreviated, usage: .road).locale(Locale(identifier: "fr_FR")))) // 5 km
// (French puts a narrow no-break space, U+202F, between number and unit.)

let heat = Measurement(value: 30, unit: UnitTemperature.celsius)
print(heat.formatted(.measurement(width: .abbreviated).locale(us))) // 86°F
print(heat.formatted(.measurement(width: .narrow).locale(us))) // 86°: narrow leaves out the scale
print(heat.formatted(.measurement(width: .abbreviated, usage: .asProvided).locale(us))) // 30°C

// The number inside can have its own style.
let precise = Measurement(value: 1.23456, unit: UnitMass.kilograms)
print(precise.formatted(.measurement(width: .abbreviated, usage: .asProvided, numberFormatStyle: .number.precision(.fractionLength(1))).locale(us))) // 1.2 kg

// TRY IT: format 100 km for road use in en_GB. Which unit does it use?
