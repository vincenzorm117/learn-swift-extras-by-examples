// 106: Disabled tests and known issues
//
// .disabled("reason") keeps a test in the code but skips it, and the report
// says it was skipped and why. .enabled(if:) decides when the tests run. For a
// test that fails because of a bug you know about, wrap the failing part in
// withKnownIssue: the failure is reported as expected, and the run still
// passes. When the bug is fixed, the run tells you to remove the wrapper.
//
// Run: ./run 106

import Foundation
import Testing

func slug(_ title: String) -> String {
    // Known bug: punctuation is kept, so "Hello, world!" becomes
    // "hello,-world!" rather than "hello-world".
    title.lowercased().split(separator: " ").joined(separator: "-")
}

@Test func simpleTitle() {
    #expect(slug("Learn Swift") == "learn-swift")
}

@Test(.disabled("slugs for other scripts are not designed yet"))
func greekTitle() {
    #expect(slug("Καλημέρα κόσμε") == "kalimera-kosme")
}

// Runs only when the condition is true when the tests start.
@Test(.enabled(if: ProcessInfo.processInfo.environment["CI"] != nil,
               "runs only on the build server"))
func onlyOnCI() {
    #expect(slug("A B") == "a-b")
}

@Test func punctuation() {
    withKnownIssue("punctuation is not removed yet") {
        #expect(slug("Hello, world!") == "hello-world")
    }
    // Code after the wrapper is checked as usual.
    #expect(slug("Hello world") == "hello-world")
}

// For a failure that only happens now and then, add isIntermittent: true.
// Then it is fine whether or not the issue shows up.
@Test func sometimesFails() {
    withKnownIssue(isIntermittent: true) {
        #expect(Int.random(in: 1...6) != 6)
    }
}

// The report marks each case:
// Test greekTitle() skipped: "slugs for other scripts are not designed yet"
// Test onlyOnCI() skipped: "runs only on the build server"
// Test punctuation() passed after 0.001 seconds with 1 known issue.
// Test run with 5 tests in 0 suites passed after 0.001 seconds with 1 known
// issue (sometimesFails adds a second known issue about one run in six).

// TRY IT: fix slug so that it drops punctuation. What does the report say
// about the withKnownIssue that no longer fails?
