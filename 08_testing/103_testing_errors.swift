// 103: Testing that code throws
//
// `#expect(throws: SomeError.self) { ... }` passes only if the closure throws
// an error of that type. With an Equatable error, pass the exact value
// instead. #expect also returns the error it caught, so you can check its
// details. A test marked `throws` fails if an error escapes from it.
//
// Run: ./run 103

import Testing

enum PasswordError: Error, Equatable {
    case tooShort(minimum: Int)
    case noDigit
}

func checkPassword(_ text: String) throws(PasswordError) {
    guard text.count >= 8 else { throw .tooShort(minimum: 8) }
    guard text.contains(where: \.isNumber) else { throw .noDigit }
}

@Test func shortPasswordThrows() {
    // Any PasswordError will do.
    #expect(throws: PasswordError.self) {
        try checkPassword("abc")
    }
}

@Test func missingDigitThrowsNoDigit() {
    // Exactly this error, compared with ==.
    #expect(throws: PasswordError.noDigit) {
        try checkPassword("abcdefgh")
    }
}

@Test func inspectTheError() throws {
    // The caught error comes back, as an optional: nil if nothing was thrown.
    let error = try #require(#expect(throws: PasswordError.self) {
        try checkPassword("abc")
    })
    if case .tooShort(let minimum) = error {
        #expect(minimum == 8)
    } else {
        Issue.record("unexpected error \(error)")
    }
}

@Test func goodPasswordDoesNotThrow() throws {
    // Calling it with try is enough: if it throws, the test fails.
    try checkPassword("correct horse 9")
    // Or say it outright, which reads well in a report:
    #expect(throws: Never.self) {
        try checkPassword("battery staple 7")
    }
}

// Inside the closure, the throwing call still needs try.
// @Test func noTry() { #expect(throws: PasswordError.self) { checkPassword("abc") } } // ERROR: call can throw, but it is not marked with 'try' and the error is not handled

// TRY IT: add a rule that the password may not contain spaces, with a new
// error case, and a test for it.
