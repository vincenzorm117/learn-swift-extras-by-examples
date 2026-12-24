// 068: Continuations: wrapping callback code
//
// Older APIs report back by calling a completion handler later. A
// continuation turns such an API into an async function: the task pauses in
// `withCheckedContinuation`, and the callback resumes it with a value. Each
// continuation must be resumed exactly once. A checked continuation
// complains at run time if you forget, or resume twice.
//
// Run: ./run 68

import Foundation

// An old-style API that calls back on another thread, a little later.
func legacyLookUp(_ id: Int, completion: @escaping @Sendable (String?) -> Void) {
    DispatchQueue.global().asyncAfter(deadline: .now() + .milliseconds(10)) {
        completion(id == 1 ? "Ada" : nil)
    }
}

// The async version.
func lookUp(_ id: Int) async -> String? {
    await withCheckedContinuation { continuation in
        legacyLookUp(id) { name in
            continuation.resume(returning: name) // exactly once
        }
    }
}

print(await lookUp(1) ?? "nobody") // Ada
print(await lookUp(2) ?? "nobody") // nobody

// The throwing form resumes with either a value or an error.
struct NoSuchUser: Error { let id: Int }

func requireUser(_ id: Int) async throws -> String {
    try await withCheckedThrowingContinuation { continuation in
        legacyLookUp(id) { name in
            if let name {
                continuation.resume(returning: name)
            } else {
                continuation.resume(throwing: NoSuchUser(id: id))
            }
        }
    }
}

do {
    print(try await requireUser(1)) // Ada
    print(try await requireUser(7))
} catch {
    print(error) // NoSuchUser(id: 7)
}

// A callback that already hands over a Result can resume with it directly.
func legacyResult(completion: @escaping @Sendable (Result<Int, any Error>) -> Void) {
    DispatchQueue.global().async { completion(.success(42)) }
}
let answer = try await withCheckedThrowingContinuation { continuation in
    legacyResult { continuation.resume(with: $0) }
}
print(answer) // 42

// withUnsafeContinuation skips the checks, for a little speed. Prefer the
// checked form unless you have measured a need.

// TRY IT: wrap `legacyLookUp` for a list of ids, returning every name found.
