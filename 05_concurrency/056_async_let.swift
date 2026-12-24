// 056: async let: starting work side by side
//
// `async let x = work()` starts `work()` straight away, as a child task, and
// carries on without waiting. You wait for it later, where you `await x`. Two
// or three async lets therefore wait at the same time, and the total time is
// about the longest one rather than the sum.
//
// Run: ./run 56

func fetchNumber(_ n: Int, ms: Int) async -> Int {
    try? await Task.sleep(for: .milliseconds(ms))
    return n
}

let clock = ContinuousClock()
let start = clock.now

async let first = fetchNumber(1, ms: 30)  // starts now
async let second = fetchNumber(2, ms: 30) // starts now too
async let third = fetchNumber(3, ms: 30)  // and this one

// All three are running. Waiting for them together:
let sum = await first + second + third
let elapsed = clock.now - start

print(sum)                             // 6
print(elapsed < .milliseconds(80))     // true: about 30 ms, not 90

// The same works with throwing functions: `try await` where you read it.
struct Broken: Error {}

func mightFail(_ ok: Bool) async throws -> String {
    try await Task.sleep(for: .milliseconds(5))
    if !ok { throw Broken() }
    return "fine"
}

func both() async {
    async let good = mightFail(true)
    async let bad = mightFail(false)
    do {
        print(try await good) // fine
        print(try await bad)  // throws, so this print is skipped
    } catch {
        print("caught \(error)") // caught Broken()
    }
}
await both()

// An async let that is never awaited is cancelled and then awaited for you
// when its scope ends. It never outlives the function that started it.

// An async let is a constant: it cannot be a var.
// async var counter = fetchNumber(4, ms: 1) // ERROR: 'async' can only be used with 'let' declarations

// TRY IT: give the three fetches 10, 20 and 40 ms. About how long does the
// sum take now?
