// 136: cycled() and striding(by:)
//
// cycled() repeats a collection forever; cycled(times:) a set number of times.
// Because the forever version never ends, pair it with something that does,
// such as zip or prefix. striding(by:) takes every n-th element of any
// collection, like stride(from:to:by:) does for numbers.
//
// Run: ./run 136

import Algorithms

// Hand out turns in rotation: zip stops when the shorter side ends.
let players = ["Ann", "Bo", "Cat"]
let turns = ["deal", "bid", "play", "score", "shuffle"]
for (player, turn) in zip(players.cycled(), turns) {
    print(player, turn)
}
// Ann deal, Bo bid, Cat play, Ann score, Bo shuffle

print(Array([1, 2].cycled(times: 3))) // [1, 2, 1, 2, 1, 2]
print(Array("ab".cycled().prefix(5)))  // ["a", "b", "a", "b", "a"]

// Every second element, starting with the first.
let letters = Array("abcdefgh")
print(String(letters.striding(by: 2))) // aceg
print(String(letters.dropFirst().striding(by: 2))) // bdfh

// Alternate rows of a table, without counting indices by hand.
let rows = ["header", "r1", "r2", "r3", "r4", "r5"]
print(Array(rows.dropFirst().striding(by: 2))) // ["r1", "r3", "r5"]

// A step must be at least 1.
// print(Array(letters.striding(by: 0))) // crashes at run time: the step must be greater than zero

// Looping over cycled() without a limit never stops:
// for p in players.cycled() { print(p) } // prints forever

// TRY IT: zip ["red", "amber", "green"].cycled() with 1...7 to print the
// state of a traffic light at each of 7 ticks.
