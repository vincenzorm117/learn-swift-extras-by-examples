// 129: TreeDictionary: a dictionary that is cheap to copy and change
//
// TreeDictionary is to Dictionary what TreeSet is to Set (lesson 128): the
// same API, stored as a tree whose nodes are shared between copies. Changing
// one key in a copy of a large dictionary costs a few nodes, not a copy of
// everything. Here it keeps every version of a program's settings.
//
// Run: ./run 129

import Collections

var settings: TreeDictionary = ["theme": "light", "font": "Menlo", "size": "12"]
settings["size"] = "14"
print(settings["size"] ?? "-", settings.count) // 14 3

// No fixed order, as with Dictionary: sort the keys to print them.
for key in settings.keys.sorted() {
    print(key, "=", settings[key]!)
}
// font = Menlo
// size = 14
// theme = light

// Keep each version as the user changes things. Old versions stay as they
// were, and they share storage with the new ones.
var history = [settings]
func change(_ history: inout [TreeDictionary<String, String>], _ key: String, to value: String) {
    var next = history.last! // a copy: cheap, it shares the nodes
    next[key] = value        // copies only the nodes on the way to this key
    history.append(next)
}
change(&history, "theme", to: "dark")
change(&history, "size", to: "16")
change(&history, "theme", to: "solarized")

print(history.map { $0["theme"]! }) // ["light", "dark", "dark", "solarized"]

// Undo: drop the last version and use the one before.
history.removeLast()
print(history.last!["theme"]!, history.last!["size"]!) // dark 16

// The usual dictionary tools work: merging, mapValues, filter.
let defaults: TreeDictionary = ["theme": "light", "tabs": "4"]
let merged = history.last!.merging(defaults) { current, _ in current }
print(merged.keys.sorted()) // ["font", "size", "tabs", "theme"]
let numbers = merged.compactMapValues { Int($0) }
print(numbers.count) // 2: size and tabs are numbers

// Keys must be Hashable, just like a Dictionary's.
// struct Point { var x = 0 }; let d: TreeDictionary<Point, Int> = [:] // ERROR: type 'Point' does not conform to protocol 'Hashable'

// TRY IT: write a function that lists which keys differ between two
// versions in the history.
