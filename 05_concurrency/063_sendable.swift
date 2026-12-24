// 063: Sendable: what may cross between tasks
//
// A value passed from one task or actor to another must be safe to share:
// it must be Sendable. A struct or enum made of Sendable parts is Sendable
// by itself, as long as it is not public (a public type must say so). A
// class is Sendable if it is final with only Sendable `let` constants, or if
// it is isolated to a global actor such as @MainActor. Actors are always
// Sendable, because they guard their own state. The compiler checks every
// crossing.
//
// Run: ./run 63

struct Point { var x: Int; var y: Int } // Sendable without saying so
enum Light { case red, green }          // so is this

final class Settings: Sendable {        // final, and only lets: fine
    let name: String
    init(name: String) { self.name = name }
}

class Counter {                         // has a var: not Sendable
    var count = 0
}

func useEverywhere() async {
    let point = Point(x: 1, y: 2)
    let settings = Settings(name: "dark")
    let task = Task.detached { // runs elsewhere, so its captures must be Sendable
        "\(point.x + point.y) \(settings.name)"
    }
    print(await task.value) // 3 dark
}
await useEverywhere()

// A Counter may move into a task if nothing uses it afterwards: then there
// is nobody to race with. The compiler follows this for you.
func handOver() async {
    let counter = Counter()
    let task = Task.detached {
        counter.count += 1
        return counter.count
    }
    print(await task.value) // 1
}
await handOver()

// Using it on both sides at once is a data race, and an error.
func shareBadly() async {
    let counter = Counter()
    // Task.detached { counter.count += 1 }; print(counter.count) // ERROR: risks causing data races
    print(counter.count) // 0
}
await shareBadly()

// A type that says it is Sendable must deserve it.
// struct Wrapper: Sendable { let counter: Counter } // ERROR: stored property 'counter' of 'Sendable'-conforming struct 'Wrapper' has non-Sendable type 'Counter'

// When you guard the state yourself, for example with a lock (lesson 069),
// `@unchecked Sendable` tells the compiler to trust you. Use it rarely.

// TRY IT: make Counter an actor instead, and share it with two tasks.
