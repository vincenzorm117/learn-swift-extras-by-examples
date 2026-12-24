// 180: Peer macros: adding a declaration beside one
//
// An attached macro is an attribute on a declaration. A peer macro adds new
// declarations next to it, leaving the original alone. @AddAsync reads a
// function that reports its result through a completion handler, and writes
// an async version with the same name, so callers can simply await it. See
// AddAsyncMacros/AddAsyncMacro.swift.
//
// Run: ./run 180

import AddAsync
import Dispatch

struct Weather {
    // Old style: the answer arrives later, in a closure.
    @AddAsync
    func forecast(for city: String, days: Int, completion: @escaping @Sendable (String) -> Void) {
        DispatchQueue.global().async {
            completion("\(city): sunny for \(days) days")
        }
    }

    @AddAsync
    func temperature(_ city: String, completion: @escaping @Sendable (Int) -> Void) {
        completion(city.count * 3)
    }
}

// The macro added, beside each function:
//     func forecast(for city: String, days: Int) async -> String {
//         await withCheckedContinuation { continuation in
//             forecast(for: city, days: days) { continuation.resume(returning: $0) }
//         }
//     }

let weather = Weather()
print(await weather.forecast(for: "Oslo", days: 3)) // Oslo: sunny for 3 days
print(await weather.temperature("Lima"))           // 12

// The original is still there.
weather.temperature("Rome") { print("callback:", $0) } // callback: 12

// The macro checks what it is attached to.
// @AddAsync var name = "x" // ERROR: @AddAsync can only be attached to a function
// struct Bad { @AddAsync func run() {} } // ERROR: @AddAsync needs a last parameter like completion: @escaping (Value) -> Void

// TRY IT: give the async version a different name, such as forecastAsync.
// What must change in the macro's declaration (`names:`)?
