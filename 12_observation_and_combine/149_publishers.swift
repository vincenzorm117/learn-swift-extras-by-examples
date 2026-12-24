// 149: Combine: publishers
//
// Combine is Apple's older framework for values that arrive over time. A
// publisher sends values to whoever subscribes, then perhaps a completion:
// finished, or failed with an error. Its type says both: Publisher<Output,
// Failure>. Nothing happens until something subscribes; `sink` is the simplest
// way, and the next lesson looks at it closely. Combine is Apple-only; on other
// platforms, async sequences (lesson 074) do the same jobs.
//
// Run: ./run 149

import Combine

// Just sends one value, then finishes. It can never fail: its Failure is Never.
_ = Just(42).sink { print("Just:", $0) } // Just: 42

// Every sequence has a publisher that sends its elements in order.
_ = [1, 2, 3].publisher.sink { print("array:", $0) }
// array: 1
// array: 2
// array: 3

// Empty sends nothing and finishes. Fail sends nothing and fails.
_ = Empty<Int, Never>().sink { print("never printed", $0) }

// A Future produces one value later, by calling `promise` once. Note that it
// starts its work when it is created, not when someone subscribes.
let answer = Future<Int, Never> { promise in
    print("future is working")
    promise(.success(6 * 7))
}
print("future made") // printed after "future is working"
_ = answer.sink { print("Future:", $0) } // Future: 42
_ = answer.sink { print("again:", $0) }  // again: 42 (the result is kept)

// Publishers have long types; eraseToAnyPublisher hides the details.
let numbers: AnyPublisher<Int, Never> = (1...3).publisher.eraseToAnyPublisher()
_ = numbers.sink { print("any:", $0) } // any: 1, any: 2, any: 3, one per line

// Just cannot fail, so asking for a failure handler alone does not fit.
// _ = Just(1).sink(receiveCompletion: { _ in }) // ERROR: missing argument for parameter 'receiveValue' in call

// TRY IT: make a publisher of the letters in "swift" and print each one.
