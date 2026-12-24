// 054: async functions
//
// An `async` function can pause while it waits for something slow, such as a
// timer, a file or the network, and give the thread back for other work in the
// meantime. You call it with `await`, which marks the place where the caller
// may pause too. Top-level code in a lesson file may use `await` directly.
//
// Run: ./run 54

func slowGreeting(for name: String) async -> String {
    try? await Task.sleep(for: .milliseconds(10)) // stands in for slow work
    return "Hello, \(name)!"
}

let greeting = await slowGreeting(for: "Ada")
print(greeting) // Hello, Ada!

// An async function can throw as well. The caller then writes `try await`,
// in that order.
struct NotFound: Error {}

func lookUpName(id: Int) async throws -> String {
    try await Task.sleep(for: .milliseconds(5))
    guard id == 1 else { throw NotFound() }
    return "Ada"
}

do {
    print(try await lookUpName(id: 1)) // Ada
    print(try await lookUpName(id: 2)) // not printed: this one throws
} catch {
    print("failed: \(error)") // failed: NotFound()
}

// Forgetting `await` is a compile error, so every place that may pause is
// visible when you read the code.
// let quiet = slowGreeting(for: "Bo") // ERROR: expression is 'async' but is not marked with 'await'

// A plain (synchronous) function cannot wait, so it cannot call an async one.
func plainFunction() {
    // _ = await slowGreeting(for: "Cy") // ERROR: 'async' call in a function that does not support concurrency
}
plainFunction()

// TRY IT: write `func add(_ a: Int, _ b: Int) async -> Int` that sleeps for
// 5 milliseconds before it returns, and print `await add(2, 3)`.
