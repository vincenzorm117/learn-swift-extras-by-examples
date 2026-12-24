// 104: Async tests
//
// A test function can be async, and then it can await anything: async
// functions, actors, tasks. The test ends when the function returns, so there
// is nothing to wait for by hand. A test can also be pinned to the main actor
// with @MainActor, for code that must run there.
//
// Run: ./run 104

import Testing

actor BankAccount {
    private(set) var balance = 0

    func deposit(_ amount: Int) {
        balance += amount
    }
}

func fetchGreeting(for name: String) async throws -> String {
    try await Task.sleep(for: .milliseconds(10)) // stands in for real work
    return "Hello, \(name)"
}

@Test func awaitsAResult() async throws {
    let greeting = try await fetchGreeting(for: "Ada")
    #expect(greeting == "Hello, Ada")
}

@Test func manyDepositsAddUp() async {
    let account = BankAccount()
    // A hundred deposits at once, from a task group (lesson 058).
    await withTaskGroup(of: Void.self) { group in
        for _ in 1...100 {
            group.addTask { await account.deposit(5) }
        }
    }
    // Reading an actor's property from outside needs await too.
    #expect(await account.balance == 500)
}

@MainActor
final class Screen {
    var title = "untitled"
}

@Test @MainActor func runsOnTheMainActor() {
    let screen = Screen() // fine: the test runs on the main actor
    screen.title = "Home"
    #expect(screen.title == "Home")
}

// Outside an async test, there is no way to await.
// @Test func notAsync() { let g = try await fetchGreeting(for: "Ada") } // ERROR: 'async' call in a function that does not support concurrency

// TRY IT: add a `withdraw` method that refuses to go below zero, and an async
// test that withdraws more than the balance.
