// 146: @Observable without SwiftUI
//
// `@Observable` is a macro from the Observation module. It turns the stored
// properties of a class into tracked ones, so that other code can be told when
// they change. SwiftUI uses it to redraw views, but it is plain Swift and works
// in any program. On its own it changes nothing you can see: the class still
// reads and writes like any other. The next lessons watch it.
//
// Run: ./run 146

import Observation

@Observable
final class Player {
    var name: String
    var score = 0

    // Computed properties are not stored, so there is nothing to track; but
    // reading one reads `score`, and that read is what gets tracked.
    var level: Int { score / 100 + 1 }

    // Opt a stored property out of tracking.
    @ObservationIgnored var lastSaved = "never"

    init(name: String) {
        self.name = name
    }
}

let player = Player(name: "Ada")
player.score += 250
print(player.name, player.score, player.level) // Ada 250 3

// The macro also adds a conformance to the Observable protocol, so a player
// can be passed where `some Observable` is wanted.
func kind(of thing: some Observable) -> String { "observable \(type(of: thing))" }
print(kind(of: player)) // observable Player

// It is still a class: two names for one object.
let samePlayer = player
samePlayer.name = "Grace"
print(player.name) // Grace

// The macro rewrites stored properties into computed ones that report their
// reads and writes, which only makes sense for a shared object.
// @Observable struct Point { var x = 0 } // ERROR: '@Observable' cannot be applied to struct type 'Point'

// TRY IT: add a stored property `lives = 3` and a computed `isGameOver`.
