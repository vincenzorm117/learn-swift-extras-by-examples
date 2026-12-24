// 071: Structured and unstructured concurrency
//
// async let and task groups make child tasks: they live inside a scope, the
// scope waits for them, errors flow up, and cancelling the parent cancels the
// children. This is structured concurrency. `Task { }` and `Task.detached`
// are unstructured: nothing waits for them or cancels them unless you keep
// the handle and do it yourself. Prefer structured tasks where you can.
//
// Run: ./run 71

func work(_ name: String) async -> String {
    do {
        try await Task.sleep(for: .milliseconds(200))
        return "\(name) finished"
    } catch {
        return "\(name) cancelled"
    }
}

// Structured: cancelling the parent reaches the children.
let parent = Task {
    await withTaskGroup(of: String.self) { group in
        group.addTask { await work("child 1") }
        group.addTask { await work("child 2") }
        var results: [String] = []
        for await result in group { results.append(result) }
        return results.sorted()
    }
}
try? await Task.sleep(for: .milliseconds(10))
parent.cancel()
print(await parent.value) // ["child 1 cancelled", "child 2 cancelled"]

// Unstructured: a Task made inside another is not its child. Cancelling the
// outer one leaves it running.
let inner = Mutable()
let outer = Task {
    inner.task = Task { await work("inner task") }
    return await work("outer task")
}
try? await Task.sleep(for: .milliseconds(10))
outer.cancel()
print(await outer.value)               // outer task cancelled
print(await inner.task?.value ?? "")   // inner task finished: nobody cancelled it

// A place for the handle, so we can wait for it above. Top-level code is on
// the main actor, and so is this class.
@MainActor final class Mutable { var task: Task<String, Never>? }

// The scope also waits: a task group never returns while a child is still
// running, so work cannot leak out of the function that started it.
func structuredScope() async -> Int {
    await withTaskGroup(of: Int.self) { group in
        group.addTask { try? await Task.sleep(for: .milliseconds(20)); return 1 }
        return 0 // even if we return early, the group waits for the child
    }
}
let clock = ContinuousClock()
let elapsed = await clock.measure { _ = await structuredScope() }
print(elapsed >= .milliseconds(20)) // true

// TRY IT: in `outer`, keep the handle and cancel the inner task when the
// outer one sees that it was cancelled.
