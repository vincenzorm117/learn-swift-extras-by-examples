// 099: A first test
//
// A test is a function marked @Test. Inside it, #expect checks a condition:
// if it is false, the test fails and the report shows the values involved.
// Apple's older framework, XCTest, needs Xcode to run, so this course uses
// Swift Testing, which comes with Swift itself. Every lesson in this section
// is a test target, and ./run runs its tests with `swift test`.
//
// Run: ./run 99

import Testing

// The code under test. In a real project it lives in a module of its own, and
// a separate test target imports it with `@testable import`. Here the code
// and its tests share one file, so that each lesson stays in one place.
func fahrenheit(celsius: Double) -> Double {
    celsius * 9 / 5 + 32
}

@Test func freezingPoint() {
    #expect(fahrenheit(celsius: 0) == 32)
}

// The text in @Test("...") is the name shown in the report.
@Test("Water boils at 212 degrees Fahrenheit")
func boilingPoint() {
    #expect(fahrenheit(celsius: 100) == 212)
}

@Test func belowZero() {
    #expect(fahrenheit(celsius: -40) == -40) // the two scales meet at -40
    #expect(fahrenheit(celsius: -10) < 32)   // any condition will do
}

// #expect wants a Bool, not just any value.
// @Test func notACondition() { #expect(fahrenheit(celsius: 0)) } // ERROR: cannot convert value of type 'Double' to expected argument type 'Bool'

// ./run 99 builds the tests and runs them. It prints a line as each test
// starts and passes, then a summary:
// Test run with 3 tests in 0 suites passed after 0.001 seconds.
// Tests run in parallel, so the lines can come in a different order each time.

// TRY IT: add a test that 37 degrees Celsius is 98.6 degrees Fahrenheit. Does
// == work, or does rounding get in the way?
