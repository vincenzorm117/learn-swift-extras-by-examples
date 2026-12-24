// 153: Combining publishers: merge, combineLatest, zip
//
// Three ways to join publishers. merge sends every value from any of them as
// it comes. combineLatest sends a tuple of the latest value from each, once
// every one has sent something. zip pairs the first with the first, the second
// with the second, and waits for both. Subjects let us choose the order.
//
// Run: ./run 153

import Combine

// Each way gets fresh subjects and the same sends, in this order:
// letter a, letter b, number 1, number 2, number 3.
func play(_ label: String,
          _ combine: (PassthroughSubject<String, Never>, PassthroughSubject<Int, Never>) -> AnyPublisher<String, Never>) {
    let letters = PassthroughSubject<String, Never>()
    let numbers = PassthroughSubject<Int, Never>()
    var seen: [String] = []
    let subscription = combine(letters, numbers).sink { seen.append($0) }
    letters.send("a")
    letters.send("b")
    numbers.send(1)
    numbers.send(2)
    numbers.send(3)
    subscription.cancel()
    print(label, seen.joined(separator: " "))
}

play("merge:") { letters, numbers in
    letters.merge(with: numbers.map(String.init)).eraseToAnyPublisher()
}
// merge: a b 1 2 3            (everything, as it comes)

play("combineLatest:") { letters, numbers in
    letters.combineLatest(numbers).map { "\($0)\($1)" }.eraseToAnyPublisher()
}
// combineLatest: b1 b2 b3     (nothing until both have sent; then the latest of each)

play("zip:") { letters, numbers in
    letters.zip(numbers).map { "\($0)\($1)" }.eraseToAnyPublisher()
}
// zip: a1 b2                  (firsts paired; 3 waits for a third letter)

var subscriptions = Set<AnyCancellable>()

// combineLatest suits "recompute when any input changes", like a form.
let username = CurrentValueSubject<String, Never>("")
let password = CurrentValueSubject<String, Never>("")
username.combineLatest(password)
    .map { !$0.isEmpty && $1.count >= 8 }
    .removeDuplicates()
    .sink { print("can sign in:", $0) }
    .store(in: &subscriptions)
// can sign in: false
username.value = "ada"
password.value = "correct horse"
// can sign in: true

// zip needs publishers with the same failure type; merge also needs the same
// output type.
// _ = PassthroughSubject<String, Never>().merge(with: PassthroughSubject<Int, Never>()) // ERROR: no exact matches in call to instance method 'merge'

// TRY IT: add letters.send("c") at the end of play. What changes in each
// line?
