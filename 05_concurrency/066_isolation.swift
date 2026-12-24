// 066: Isolation: nonisolated, isolated parameters and #isolation
//
// Every piece of code is either isolated to some actor or nonisolated. Inside
// an actor, `nonisolated` marks a member that does not touch the guarded
// state, so it can be used without await. An `isolated` parameter does the
// opposite for a function outside the actor: the function runs on the
// actor it is given. `#isolation` names the caller's actor, if any.
//
// Run: ./run 66

actor Thermostat {
    let room: String
    var celsius = 20

    init(room: String) { self.room = room }

    // Uses only the constant `room`, so needs no actor.
    nonisolated var label: String { "thermostat in \(room)" }

    // nonisolated func peek() -> Int { celsius } // ERROR: actor-isolated property 'celsius' can not be referenced from a nonisolated context
}

let kitchen = Thermostat(room: "kitchen")
print(kitchen.label) // thermostat in kitchen: no await needed

// This function is not part of the actor, but because its parameter is
// `isolated`, it runs on that actor and may change it without await. The
// caller awaits once, for the whole function.
func warmUp(_ thermostat: isolated Thermostat, by degrees: Int) {
    for _ in 0..<degrees {
        thermostat.celsius += 1
    }
}
await warmUp(kitchen, by: 3)
print(await kitchen.celsius) // 23

// `#isolation` gives the caller's actor as an `isolated (any Actor)?`
// default. A function written like this runs wherever its caller is, and so
// can work on the caller's non-Sendable values without sending them anywhere.
func whereAmI(_ isolation: isolated (any Actor)? = #isolation) -> String {
    if let isolation {
        return "on \(type(of: isolation))"
    }
    return "not on any actor"
}

print(whereAmI()) // on MainActor: top-level code is on the main actor

extension Thermostat {
    func report() -> String { whereAmI() } // called from inside the actor
}
print(await kitchen.report()) // on Thermostat

func detachedReport() async -> String {
    await Task.detached { whereAmI() }.value // a detached task has no actor
}
print(await detachedReport()) // not on any actor

// TRY IT: add a nonisolated method `describe(_ other: Thermostat)` that
// returns both rooms' names.
