// 077: AsyncThrowingStream
//
// AsyncThrowingStream is AsyncStream for work that can fail. Besides `yield`
// and `finish()`, its continuation has `finish(throwing:)`, which ends the
// stream with an error. The consumer loops with `for try await`, and the
// error comes out of the loop where a `catch` can handle it.
//
// Run: ./run 77

struct ReadError: Error {
    let line: Int
}

// Pretends to read numbered records, and fails on a bad one.
func records(_ lines: [String]) -> AsyncThrowingStream<Int, any Error> {
    AsyncThrowingStream { continuation in
        let reader = Task {
            for (index, line) in lines.enumerated() {
                try? await Task.sleep(for: .milliseconds(2))
                guard let value = Int(line) else {
                    continuation.finish(throwing: ReadError(line: index + 1))
                    return
                }
                continuation.yield(value)
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in reader.cancel() }
    }
}

do {
    var total = 0
    for try await value in records(["10", "20", "30"]) {
        total += value
    }
    print("total \(total)") // total 60
} catch {
    print("unexpected: \(error)")
}

do {
    for try await value in records(["1", "two", "3"]) {
        print("read \(value)") // read 1
    }
} catch let error as ReadError {
    print("bad record on line \(error.line)") // bad record on line 2
}

// The values before the error still arrive. Ending with an error is final:
// nothing yielded afterwards reaches the loop.

// AsyncThrowingStream can also be made with makeStream, just like
// AsyncStream, and the stream may be filled from a throwing task.
let (stream, continuation) = AsyncThrowingStream.makeStream(of: String.self)
Task {
    continuation.yield("first")
    continuation.finish(throwing: CancellationError())
}
do {
    for try await item in stream { print(item) } // first
} catch {
    print(type(of: error)) // CancellationError
}

// A throwing stream must be read with try.
// for await item in stream { print(item) } // ERROR: for-in loop can throw, but is not marked with 'try'

// TRY IT: change records so that it skips bad lines instead of failing.
