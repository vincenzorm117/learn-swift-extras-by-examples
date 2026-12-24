// 060: Sleeping, clocks and timeouts
//
// `Task.sleep(for:)` pauses the task without blocking a thread. A clock
// measures time: ContinuousClock keeps counting while the computer sleeps,
// SuspendingClock does not. Swift has no built-in timeout, but a throwing
// task group makes one: race the work against a sleep, keep whichever
// finishes first, and cancel the other.
//
// Run: ./run 60

let clock = ContinuousClock()

// clock.measure times a piece of work and returns a Duration.
let taken = await clock.measure {
    try? await Task.sleep(for: .milliseconds(15))
}
print(taken >= .milliseconds(15)) // true

// Sleep until a deadline instead of for a duration.
let deadline = clock.now.advanced(by: .milliseconds(10))
try await Task.sleep(until: deadline, clock: clock)
print(clock.now >= deadline) // true

// A Duration prints in seconds, and can be built in several units.
print(Duration.milliseconds(1500)) // 1.5 seconds
print(Duration.seconds(2) + .milliseconds(250)) // 2.25 seconds

struct TimedOut: Error {}

// Runs `work`, but gives up with TimedOut after `limit`.
func withTimeout<T: Sendable>(
    _ limit: Duration,
    _ work: @escaping @Sendable () async throws -> T
) async throws -> T {
    try await withThrowingTaskGroup(of: T.self) { group in
        group.addTask { try await work() }
        group.addTask {
            try await Task.sleep(for: limit)
            throw TimedOut()
        }
        let first = try await group.next()! // whichever finishes first
        group.cancelAll() // stop the loser
        return first
    }
}

let quick = try await withTimeout(.milliseconds(100)) {
    try await Task.sleep(for: .milliseconds(5))
    return "quick answer"
}
print(quick) // quick answer

do {
    _ = try await withTimeout(.milliseconds(10)) {
        try await Task.sleep(for: .seconds(5))
        return "too slow"
    }
} catch {
    print(error) // TimedOut()
}

// TRY IT: make withTimeout return nil instead of throwing when time runs out.
