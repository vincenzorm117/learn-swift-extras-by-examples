// 057: Task: starting work that runs on its own
//
// `Task { ... }` starts a new task that runs alongside the code that made
// it. It returns a handle: `await task.value` waits for the result. A plain
// function cannot await, but it can start a Task. A lesson ends when its last
// line runs, so wait for the tasks you start, or their work is lost.
//
// Run: ./run 57

func square(_ n: Int) async -> Int {
    try? await Task.sleep(for: .milliseconds(10))
    return n * n
}

let task = Task {
    await square(7)
}
print("the task is running") // printed first: nothing waits yet
print(await task.value)       // 49

// A task that throws gives `Task<Success, any Error>`. Reading its value
// then needs `try`.
struct TooBig: Error {}

let checked = Task {
    let n = await square(20)
    if n > 100 { throw TooBig() }
    return n
}
do {
    print(try await checked.value)
} catch {
    print("failed: \(error)") // failed: TooBig()
}

// A synchronous function cannot await, but it can start a task and hand
// back the handle.
func startCounting() -> Task<Int, Never> {
    Task {
        var total = 0
        for n in 1...3 { total += await square(n) }
        return total
    }
}
let counting = startCounting()
print(await counting.value) // 14

// A Task made here, in top-level code, runs on the main actor, like the code
// around it (lesson 064 explains the main actor). So it may use the
// top-level variables freely.
var log: [String] = []
let writer = Task { log.append("written by a task") }
await writer.value
print(log) // ["written by a task"]

// TRY IT: start two tasks that square 3 and 4, then print the sum of their
// values.
