// 183: Extension macros: adding a conformance
//
// An extension macro adds an extension to the type it is attached to, which
// can make the type conform to a protocol. @AutoDescription reads a type's
// stored properties and adds CustomStringConvertible, so print shows them in
// a tidy form. Codable and Equatable work out their code in a similar way,
// inside the compiler. See AutoDescriptionMacros/AutoDescriptionMacro.swift.
//
// Run: ./run 183

import AutoDescription

@AutoDescription
struct Point {
    var x: Int
    var y: Int
    var length: Double { (Double(x * x + y * y)).squareRoot() } // computed: left out
    static let origin = Point(x: 0, y: 0)                     // static: left out
}

// The macro added:
//     extension Point: CustomStringConvertible {
//         var description: String { "Point(x: \(x), y: \(y))" }
//     }

print(Point(x: 3, y: 4)) // Point(x: 3, y: 4)
let p: any CustomStringConvertible = Point(x: 1, y: 2)
print(p.description)     // Point(x: 1, y: 2)

@AutoDescription
final class Player {
    let name: String
    var score = 0
    init(name: String) { self.name = name }
}
let ada = Player(name: "Ada")
ada.score = 12
print(ada) // Player(name: Ada, score: 12)

// A type that already has a description is left alone: the compiler passes
// the macro no protocols to add.
@AutoDescription
struct Money: CustomStringConvertible {
    var cents: Int
    var description: String { "$\(cents / 100).\(cents % 100)" }
}
print(Money(cents: 1250)) // $12.50

// @AutoDescription enum Light { case on, off } // ERROR: @AutoDescription works on structs and classes

// TRY IT: put quotes around String values in the description, so that
// Player shows name: "Ada".
