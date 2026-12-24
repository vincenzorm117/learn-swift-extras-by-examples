// 075: Writing your own AsyncSequence
//
// An AsyncSequence needs one method, `makeAsyncIterator()`, which returns an
// iterator. The iterator has a `mutating func next() async`, which returns
// the next value, or nil when there are no more. It is the same shape as
// Sequence and IteratorProtocol, with `async` added, so `next` may wait.
//
// Run: ./run 75

// Counts down from a number, one step every few milliseconds.
struct Countdown: AsyncSequence {
    let start: Int
    let stepMs: Int

    struct Iterator: AsyncIteratorProtocol {
        var current: Int
        let stepMs: Int

        mutating func next() async -> Int? {
            guard current >= 0 else { return nil } // the end
            try? await Task.sleep(for: .milliseconds(stepMs))
            defer { current -= 1 }
            return current
        }
    }

    func makeAsyncIterator() -> Iterator {
        Iterator(current: start, stepMs: stepMs)
    }
}

for await n in Countdown(start: 3, stepMs: 5) {
    print(n == 0 ? "liftoff" : "\(n)...")
}
// 3... 2... 1... liftoff, one per line

// Every AsyncSequence gets the standard operators for free, such as
// `contains`, `first(where:)` and `reduce`.
print(await Countdown(start: 5, stepMs: 1).contains(2)) // true

// A for await loop is shorthand for calling next() until it returns nil.
func stepByHand() async {
    var iterator = Countdown(start: 1, stepMs: 1).makeAsyncIterator()
    print(await iterator.next() as Any) // Optional(1)
    print(await iterator.next() as Any) // Optional(0)
    print(await iterator.next() as Any) // nil
}
await stepByHand()

// The iterator is a local variable there for a reason. A top-level variable
// belongs to the main actor, and next() is both mutating and async: while it
// is suspended, other main-actor code could touch the same variable.
// var shared = Countdown(start: 1, stepMs: 1).makeAsyncIterator(); _ = await shared.next() // ERROR: cannot call mutating async function 'next()' on actor-isolated var 'shared'

// A sequence that can fail declares a `throws` next(). Swift then infers
// that its Failure type is `any Error`, and loops need `try`.
struct Lines: AsyncSequence {
    let text: String

    struct Iterator: AsyncIteratorProtocol {
        var lines: [Substring]

        mutating func next() async throws -> String? {
            guard let line = lines.first else { return nil }
            lines.removeFirst()
            if line.isEmpty { throw EmptyLine() }
            return String(line)
        }
    }

    func makeAsyncIterator() -> Iterator {
        Iterator(lines: text.split(separator: "\n", omittingEmptySubsequences: false))
    }
}
struct EmptyLine: Error {}

do {
    for try await line in Lines(text: "one\ntwo\n\nfour") {
        print(line) // one, two
    }
} catch {
    print("stopped: \(error)") // stopped: EmptyLine()
}

// TRY IT: write `struct Repeat: AsyncSequence` that gives the same word a
// set number of times.
