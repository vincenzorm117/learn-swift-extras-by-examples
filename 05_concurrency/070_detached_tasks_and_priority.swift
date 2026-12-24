// 070: Detached tasks and priority
//
// `Task { }` copies things from where it starts: its actor, its priority and
// its task-local values. `Task.detached { }` copies none of them: it starts
// fresh, with no actor. Priority is a hint to the system about which work
// matters most when there is more to do than threads to do it. Use it to
// keep background work out of the way, not to make code correct.
//
// Run: ./run 70

enum Trace {
    @TaskLocal static var name = "-"
}

func describe(_ isolation: isolated (any Actor)? = #isolation) -> String {
    let actor = isolation.map { "\(type(of: $0))" } ?? "no actor"
    return "\(actor), trace \(Trace.name)"
}

await Trace.$name.withValue("job-1") {
    print(await Task { describe() }.value)          // MainActor, trace job-1
    print(await Task.detached { describe() }.value) // no actor, trace -
}

// Asking for a priority. `Task.basePriority` is the priority a task was
// started with. `Task.currentPriority` can be higher: when a more urgent task
// waits for a slower one, the system raises the slow one's priority for a
// while, so that it does not hold the urgent one up.
let background = Task(priority: .background) {
    Task.basePriority
}
print(await background.value == .background) // true

// Child tasks inherit their parent's priority.
let low = Task(priority: .low) {
    async let child = Task.basePriority
    return await child
}
print(await low.value == .low) // true

// The priorities from highest to lowest. Each is a number underneath.
for priority in [TaskPriority.high, .medium, .low, .background] {
    print(priority.rawValue) // 25, 21, 17, 9
}

// A task can be given a name, which debuggers and Task.name show.
let named = Task(name: "thumbnailer") { Task.name ?? "unnamed" }
print(await named.value) // thumbnailer

// Prefer Task { } or child tasks. Reach for Task.detached only when you must
// not inherit the task-locals or the priority. To run a function off the
// main actor, marking it @concurrent (lesson 072) is usually the better tool.

// TRY IT: start a detached task with priority .high and print its
// Task.basePriority.
