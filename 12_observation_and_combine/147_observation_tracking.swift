// 147: Being told about a change: withObservationTracking
//
// `withObservationTracking` runs a closure and notes every tracked property it
// reads. The first time any of those properties is about to change, it calls
// `onChange`, once. It is not called for properties the closure did not read,
// and not again after the first change: to keep watching, track again. That is
// what SwiftUI does after each redraw.
//
// Run: ./run 147

import Observation

@Observable
final class Player {
    var name = "Ada"
    var score = 0
}

let player = Player()

func watchScore(_ player: Player) {
    withObservationTracking {
        print("reading score:", player.score) // this read is what is tracked
    } onChange: {
        // Called just before the change happens, on the thread that makes it.
        // The closure is @Sendable, so it captures nothing that is not.
        print("score is about to change")
    }
}

watchScore(player)  // reading score: 0
player.name = "Grace" // nothing: name was not read
player.score = 10     // score is about to change
player.score = 20     // nothing: onChange fires only once

watchScore(player)  // reading score: 20 (track again to keep watching)
player.score = 30     // score is about to change

// onChange runs before the new value is stored, so it is the place to say
// "something changed", not to read the new value. The next lesson gets the
// new values themselves.

// TRY IT: track `player.name` and `player.score` in one closure. Which changes
// call onChange now?
