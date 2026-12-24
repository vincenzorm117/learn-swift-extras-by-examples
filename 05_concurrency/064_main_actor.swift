// 064: The main actor
//
// The main actor is a global actor that runs code on the main thread, where
// apps update their user interface. Mark a function or type `@MainActor` to
// keep it there. Top-level code in a program's main file, such as a lesson
// file, already runs on the main actor in Swift 6, and so do the top-level
// variables. Code elsewhere must `await` to reach the main actor.
//
// Run: ./run 64

import Foundation

@MainActor
final class Screen {
    var lines: [String] = []

    func show(_ text: String) {
        lines.append(text)
    }
}

let screen = Screen() // we are on the main actor here, so no await
screen.show("ready")

// A function with no actor of its own must hop to the main actor to touch
// the screen. `await` marks the hop.
func loadAndShow() async {
    try? await Task.sleep(for: .milliseconds(5))
    await screen.show("loaded")
}
await loadAndShow()

// MainActor.run runs a closure on the main actor from anywhere.
func background() async {
    let count = await MainActor.run { screen.lines.count }
    print("lines so far: \(count)") // lines so far: 2
}
await background()

print(screen.lines) // ["ready", "loaded"]

// Main-actor code runs on the main thread.
func onMainThread() -> Bool { Thread.isMainThread }
print(onMainThread()) // true: top-level code

// MainActor.assumeIsolated checks at run time that we are on the main
// actor, and crashes if not. It lets synchronous code that is not marked
// @MainActor use main-actor things.
func refresh() {
    MainActor.assumeIsolated { screen.show("refreshed") }
}
refresh()
print(screen.lines.last ?? "") // refreshed

// Without an await, code that is not on the main actor cannot call it.
func plainHelper() {
    // screen.show("oops") // ERROR: call to main actor-isolated instance method 'show' in a synchronous nonisolated context
}
plainHelper()

// TRY IT: add a @MainActor function `clear()` and call it from loadAndShow.
