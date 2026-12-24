// 156: Combine and async/await
//
// Every publisher has a `values` property: an async sequence of what it
// sends, so `for await` can read it. Publishers that can fail give a throwing
// sequence, read with `for try await`. Going the other way, a Future can wrap
// one call to an async function. New code mostly uses async sequences; these
// are bridges to Combine code you meet.
//
// Run: ./run 156

import Combine

// for await over a publisher.
for await n in [1, 2, 3].publisher.map({ $0 * $0 }).values {
    print("square:", n)
}
// square: 1
// square: 4
// square: 9

// A failing publisher gives a throwing sequence.
struct Broken: Error {}
func rejectTwo(_ n: Int) throws -> Int {
    if n == 2 { throw Broken() }
    return n
}
do {
    for try await value in [1, 2].publisher.tryMap(rejectTwo).values {
        print("value:", value) // value: 1
    }
} catch {
    print("failed with", error) // failed with Broken()
}

// From async to Combine: run an async function inside a Future.
func loadName() async -> String {
    try? await Task.sleep(for: .milliseconds(20))
    return "Ada"
}

// A Future starts its work as soon as it is made, even with no subscriber.
// Wrap it in Deferred { } to start only when someone subscribes.
let future = Future<String, Never> { promise in
    Task {
        promise(.success(await loadName()))
    }
}
for await name in future.values {
    print("loaded:", name) // loaded: Ada
}

// A subject read with for await. `values` asks for one value at a time, and
// a PassthroughSubject drops any value nobody has asked for, so values sent
// quickly can be lost while the loop is busy. buffer keeps them until asked.
let events = PassthroughSubject<String, Never>()
let reader = Task {
    var seen: [String] = []
    let buffered = events.buffer(size: 10, prefetch: .byRequest, whenFull: .dropOldest)
    for await event in buffered.values { seen.append(event) }
    return seen // the loop ends when the subject finishes
}
try await Task.sleep(for: .milliseconds(50)) // let the reader subscribe first
events.send("start")
events.send("middle")
events.send("stop")
events.send(completion: .finished)
print(await reader.value) // ["start", "middle", "stop"]

// TRY IT: remove the buffer line and read `events.values` directly. How many
// events does the reader see now?
