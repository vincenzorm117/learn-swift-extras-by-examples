// 058: Task groups: any number of child tasks
//
// async let suits a fixed number of jobs. For a number known only when the
// program runs, use a task group: `withTaskGroup` gives you a group, you add
// one child task per job, and read the results as they finish. Results come
// in the order the tasks finish, not the order they were added, so sort them
// if order matters. The group waits for all its children before it returns.
//
// Run: ./run 58

func lengthOf(_ word: String) async -> Int {
    try? await Task.sleep(for: .milliseconds(word.count)) // longer words take longer
    return word.count
}

let words = ["actor", "await", "task", "sendable", "isolation"]

let lengths = await withTaskGroup(of: (String, Int).self) { group in
    for word in words {
        group.addTask { (word, await lengthOf(word)) }
    }
    var results: [(String, Int)] = []
    for await result in group { // in the order they finish
        results.append(result)
    }
    return results
}
for (word, length) in lengths.sorted(by: { $0.0 < $1.0 }) {
    print(word, length)
}
// actor 5, await 5, isolation 9, sendable 8, task 4

// The body can add up as it goes. Each child here is quick, but the order
// they finish in still varies, so only order-free sums are safe like this.
let total = await withTaskGroup(of: Int.self) { group in
    for n in 1...10 { group.addTask { n * n } }
    var sum = 0
    for await square in group { sum += square }
    return sum
}
print(total) // 385

// withThrowingTaskGroup lets children throw. The first error to reach the
// loop is rethrown, and the other children are cancelled.
struct BadWord: Error { let word: String }

do {
    try await withThrowingTaskGroup(of: Int.self) { group in
        for word in ["ok", "fine", ""] {
            group.addTask {
                if word.isEmpty { throw BadWord(word: word) }
                return await lengthOf(word)
            }
        }
        for try await length in group { print("length \(length)") }
    }
} catch {
    print("group failed: \(error)") // group failed: BadWord(word: "")
}
// Some "length" lines may print before the failure, depending on timing.

// When the children return nothing, a discarding group is lighter: it does
// not keep results, and frees each child as soon as it ends.
await withDiscardingTaskGroup { group in
    for n in 1...3 {
        group.addTask { try? await Task.sleep(for: .milliseconds(n)) }
    }
}
print("all three finished") // all three finished

// TRY IT: use a task group to find the longest word in `words`.
