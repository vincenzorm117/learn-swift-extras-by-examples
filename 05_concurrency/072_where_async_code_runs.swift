// 072: Where async code runs: nonisolated(nonsending) and @concurrent
//
// An actor's code runs on that actor. But where does an async function with
// no actor run? In Swift 6 mode, as this package builds it (Swift 6.4), it
// leaves the caller's actor and runs on the shared pool of background threads.
// Swift 6.2 added `nonisolated(nonsending)`, which keeps such a function on
// the caller's actor instead, and `@concurrent`, which always leaves it.
//
// Run: ./run 72

import Foundation

func onMainThread() -> Bool { Thread.isMainThread } // the main actor's thread

// No attribute: with this package's settings, it runs off the main actor.
func plain() async -> Bool { onMainThread() }

// Stays on whatever actor called it.
nonisolated(nonsending) func staysWithCaller() async -> Bool { onMainThread() }

// Always runs on the background pool, whoever calls it.
@concurrent func alwaysBackground() async -> Bool { onMainThread() }

// Top-level code runs on the main actor, so these calls come from there.
print(onMainThread())             // true
print(await plain())              // false: hopped off the main actor
print(await staysWithCaller())    // true: ran on the caller's actor
print(await alwaysBackground())   // false

// Why it matters: a function that leaves the caller's actor must be sent
// its arguments, so they must be Sendable. One that stays need not.
final class Notebook { var pages = 0 } // not Sendable

nonisolated(nonsending) func addPage(_ book: Notebook) async {
    book.pages += 1 // fine: it runs where the caller is
}
@concurrent func addPageElsewhere(_ book: Notebook) async {
    book.pages += 1
}

// The notebook belongs to the main actor here, as part of a main-actor type.
@MainActor final class Desk {
    let notebook = Notebook()

    func write() async {
        await addPage(notebook) // fine: addPage runs here, on the main actor
        // await addPageElsewhere(notebook) // ERROR: sending 'self.notebook' risks causing data races
        print(notebook.pages) // 1
    }
}
await Desk().write()

// Swift 6.2 also has an upcoming feature, NonisolatedNonsendingByDefault,
// that makes `nonsending` the default for every plain async function. Checked
// with this toolchain (Swift 6.4.4): it is still off by default, even in Swift
// 6 mode, so `plain()` runs off the main actor. A package turns it on with
// `.enableUpcomingFeature("NonisolatedNonsendingByDefault")` in its
// swiftSettings; then `plain()` prints true, and only @concurrent leaves.
// Writing the attribute, as above, makes your intent clear either way.

// TRY IT: mark `plain` as nonisolated(nonsending) and run the lesson again.
