// 011: Measurement
//
// A Measurement is a number together with its unit, such as 5 kilometres. It
// converts between units of the same kind and does arithmetic on them, and the
// type system stops you from adding a length to a weight. Showing one to a
// person is lesson 018.
//
// Run: ./run 11

import Foundation

let run = Measurement(value: 5, unit: UnitLength.kilometers)
print(run) // 5.0 km
print(run.converted(to: .miles).value) // 3.1068559611866697

// Adding two lengths in different units converts them to a common one.
let walk = Measurement(value: 800, unit: UnitLength.meters)
let total = run + walk
print(total) // 5800.0 m
print(total.converted(to: .kilometers)) // 5.8 km

// Comparison works across units too.
print(Measurement(value: 1, unit: UnitLength.miles) > run) // false

// Scaling by a plain number.
print(run * 2) // 10.0 km

let temperature = Measurement(value: 20, unit: UnitTemperature.celsius)
// Conversions are done with Double, so expect tiny errors in the last digits.
print(temperature.converted(to: .fahrenheit).value) // 67.99999999999571

let bag = Measurement(value: 2, unit: UnitMass.kilograms)
print(bag.converted(to: .pounds).value) // 4.409248840367555

// The unit's kind is part of the type, so a length and a mass do not mix.
// let nonsense = run + bag // ERROR: cannot convert value of type 'Measurement<UnitMass>' to expected argument type 'Measurement<UnitLength>'

// TRY IT: convert a marathon, 42.195 km, to miles.
