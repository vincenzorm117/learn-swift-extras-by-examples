// 067: Task-local values
//
// A task-local value is attached to the current task, like a hidden
// parameter that every function it calls can read. `withValue` sets it for
// the length of a closure. Child tasks and `Task { }` inherit it; detached
// tasks do not. It suits context such as a request ID for log lines.
//
// Run: ./run 67

enum Request {
    // "none" is the value outside any withValue.
    @TaskLocal static var id: String = "none"
}

func log(_ message: String) {
    print("[\(Request.id)] \(message)") // no parameter needed
}

log("starting up") // [none] starting up

await Request.$id.withValue("req-1") {
    log("handling")              // [req-1] handling
    async let child: Void = log("in a child task") // [req-1] in a child task
    await child
    await Task { log("in a Task") }.value // [req-1] in a Task
    await Task.detached { log("in a detached task") }.value // [none] in a detached task
}

log("done") // [none] done: the value ended with the closure

// Values can be nested: the inner one wins inside its closure.
Request.$id.withValue("outer") {
    Request.$id.withValue("inner") {
        log("nested") // [inner] nested
    }
    log("back out") // [outer] back out
}

// A task-local is read-only: only withValue can set it.
// Request.id = "x" // ERROR: cannot assign to property: 'id' is a get-only property

// TRY IT: add a second task-local, `user`, and print it in log too.
