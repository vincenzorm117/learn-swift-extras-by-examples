// 059: Cancellation
//
// Cancelling a task does not stop it by force. It sets a flag, and the task
// itself decides when to look at it and stop. `Task.isCancelled` reads the
// flag, and `try Task.checkCancellation()` throws CancellationError if it is
// set. Task.sleep throws as soon as its task is cancelled.
//
// Run: ./run 59

func countSlowly() async -> Int {
    var count = 0
    for _ in 1...100 {
        if Task.isCancelled { break } // stop politely, keeping what we have
        try? await Task.sleep(for: .milliseconds(2))
        count += 1
    }
    return count
}

let counter = Task { await countSlowly() }
try? await Task.sleep(for: .milliseconds(20))
counter.cancel()
let counted = await counter.value
print(counted > 0 && counted < 100) // true: it stopped part of the way

// Throwing is the other common way to stop.
func processItems() async throws -> Int {
    var done = 0
    for _ in 1...100 {
        try Task.checkCancellation() // throws CancellationError if cancelled
        try await Task.sleep(for: .milliseconds(2)) // also throws when cancelled
        done += 1
    }
    return done
}

let worker = Task { try await processItems() }
worker.cancel() // cancelled before it has really started
do {
    _ = try await worker.value
} catch is CancellationError {
    print("worker was cancelled") // worker was cancelled
}

// withTaskCancellationHandler runs a closure the moment the task is
// cancelled, even while the task is suspended: handy for telling some other
// system to stop.
let watched = Task {
    await withTaskCancellationHandler {
        try? await Task.sleep(for: .seconds(10)) // ends early when cancelled
        return "operation over"
    } onCancel: {
        print("onCancel ran") // runs on whichever thread called cancel()
    }
}
try? await Task.sleep(for: .milliseconds(10))
watched.cancel()
print(await watched.value) // onCancel ran, then: operation over

// TRY IT: make countSlowly return -1 when it is cancelled before counting
// anything.
