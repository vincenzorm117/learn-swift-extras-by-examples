// 155: Errors in Combine
//
// A publisher fails at most once, and then sends nothing more. tryMap is map
// with a closure that can throw; a throw becomes the failure. To recover,
// replaceError gives a fixed value, catch switches to another publisher, and
// retry subscribes again from the start. mapError changes the error's type.
//
// Run: ./run 155

import Combine

enum ReadingError: Error {
    case notANumber(String)
}

func parse(_ text: String) throws(ReadingError) -> Int {
    guard let n = Int(text) else { throw .notANumber(text) }
    return n
}

let inputs = ["4", "8", "x", "15"].publisher

// The failure ends everything: 15 is never reached.
_ = inputs.tryMap { try parse($0) }.sink(
    receiveCompletion: { print("completion:", $0) },
    receiveValue: { print("value:", $0) }
)
// value: 4
// value: 8
// completion: failure(...notANumber("x"))

// replaceError: finish normally, with a stand-in value in place of the error.
_ = inputs.tryMap { try parse($0) }
    .replaceError(with: -1)
    .sink { print("replaced:", $0) }
// replaced: 4, replaced: 8, replaced: -1, one per line

// To keep going after a bad value, handle it inside flatMap, so only the
// inner publisher for "x" fails.
_ = inputs.flatMap { text in
    Just(text).tryMap { try parse($0) }.replaceError(with: 0)
}.sink { print("each:", $0) }
// each: 4, each: 8, each: 0, each: 15

// catch replaces the failed publisher with another one.
_ = inputs.tryMap { try parse($0) }
    .catch { error in Just(99) }
    .sink { print("caught:", $0) }
// caught: 4, caught: 8, caught: 99

// retry(n) subscribes up to n more times before giving up.
var attempts = 0
_ = Deferred {
    attempts += 1
    return attempts < 3 ? Fail<String, ReadingError>(error: .notANumber("try \(attempts)")).eraseToAnyPublisher()
                        : Just("worked").setFailureType(to: ReadingError.self).eraseToAnyPublisher()
}
.retry(5)
.sink(receiveCompletion: { _ in }, receiveValue: { print($0, "after", attempts, "attempts") })
// worked after 3 attempts

// tryMap forgets the error's type: its Failure is any Error. mapError gives
// it a type again.
let typed: AnyPublisher<Int, ReadingError> = inputs
    .tryMap { try parse($0) }
    .mapError { $0 as? ReadingError ?? .notANumber("?") }
    .eraseToAnyPublisher()
_ = typed.sink(receiveCompletion: { print("typed:", $0) }, receiveValue: { _ in })
// typed: failure(...notANumber("x"))

// A publisher that can fail needs a completion handler on sink.
// _ = typed.sink { print($0) } // ERROR: referencing instance method 'sink(receiveValue:)' on 'Publisher' requires the types 'ReadingError' and 'Never' be equivalent

// TRY IT: make retry(1) instead of retry(5). What is printed?
