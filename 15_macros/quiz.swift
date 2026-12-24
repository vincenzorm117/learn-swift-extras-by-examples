// Quiz 15: Macros (lessons 176-183)
//
// Replace each todo() with your own code, then run: ./quiz 15
// Check just one challenge, such as number 3: ./quiz 15 3
// Worked answers: quiz_answers.swift, next to this file
//
// A macro is hard to test inside a quiz, since it must be a separate plug-in.
// So these challenges do the work a macro does, with the same library:
// SwiftParser turns source text into a syntax tree, SwiftSyntax lets you
// read it, and SwiftSyntaxBuilder writes new code by interpolation.

import QuizSupport // todo(), check() and expect()
import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder

// 1. Return "FUNCTION:LINE" for the place this function is called from. Use
// default values, as lesson 176 does. (Lesson 176)
func callSite(function: String = #function, line: Int = #line) -> String {
    todo()
}

// 2. Parse the source and return its first statement as an expression, or
// nil if it is not one. Parser.parse(source:) gives a SourceFileSyntax.
// (Lesson 177)
func firstExpression(in source: String) -> ExprSyntax? {
    todo()
}

// 3. Do what #stringify does: turn `a + b` into `(a + b, "a + b")`.
// (Lesson 177)
func stringified(_ expression: ExprSyntax) -> ExprSyntax {
    todo()
}

// 4. Is the expression a string literal with no interpolation? (Lesson 178)
func isPlainStringLiteral(_ expression: ExprSyntax) -> Bool {
    todo()
}

// 5. Check a URL as #url does: return "a URL cannot contain spaces" or "the
// URL has no scheme, such as https://", in that order, or nil if it is fine.
// (Lesson 178)
func urlProblem(_ text: String) -> String? {
    todo()
}

// 6. Apply #url's fix-its: spaces become %20, and "https://" is added in
// front if there is no "://". (Lesson 178)
func fixedURL(_ text: String) -> String {
    todo()
}

// 7. The value of a string literal expression, or nil. (Lesson 179)
func stringValue(_ expression: ExprSyntax) -> String? {
    todo()
}

// 8. The value of an integer literal expression such as 42 or 1_000, or nil.
// (Lesson 179)
func intValue(_ expression: ExprSyntax) -> Int? {
    todo()
}

// 9. Return the labels of a macro use's arguments, with "_" for none:
// `#repeated("a", times: 3)` gives ["_", "times"]. (Lesson 179)
func argumentLabels(of source: String) -> [String] {
    todo()
}

// 10. Pack four ASCII characters into a UInt32, first character in the top
// byte, or return nil if it is not exactly four ASCII characters.
// (Lesson 179)
func fourCharacterCode(_ text: String) -> UInt32? {
    todo()
}

// 11. Parse a function declaration and return its parameters' inside names
// (the second name if there is one). (Lesson 180)
func parameterNames(of source: String) -> [String] {
    todo()
}

// 12. Return the arguments that pass each parameter on, as @AddAsync writes
// them: "for: city, days: days", or just "city" for a parameter labelled _.
// (Lesson 180)
func forwardingArguments(of source: String) -> String {
    todo()
}

// 13. Return the type of the value a completion handler receives, given the
// whole function: for `completion: @escaping (Int) -> Void` that is "Int".
// Return nil if the last parameter is not such a handler. (Lesson 180)
func completionValueType(of source: String) -> String? {
    todo()
}

// 14. Return the names of an enum's cases, in order, including several on
// one line. (Lesson 181)
func caseNames(in source: String) -> [String] {
    todo()
}

// 15. Return the member @CaseChecks writes for one case, on one line:
// "var isRunning: Bool { if case .running = self { return true }; return false }"
// (Lesson 181)
func caseCheck(for name: String) -> String {
    todo()
}

// 16. Return the two accessors @Setting writes for a key. (Lesson 182)
func settingAccessors(key: String) -> [String] {
    todo()
}

// 17. Can @Setting be used on this property? It must be a `var`, with no
// starting value. (Lesson 182)
func canTakeSetting(_ source: String) -> Bool {
    todo()
}

// 18. Return the names of a struct's stored properties: leave out static
// ones and computed ones (those with a getter). (Lesson 183)
func storedProperties(in source: String) -> [String] {
    todo()
}

// 19. Write the extension @AutoDescription adds, as source text, on one line
// each: for Point with x and y,
//     extension Point: CustomStringConvertible {
//         var description: String { "Point(x: \(x), y: \(y))" }
//     }
// (Lesson 183)
func descriptionExtension(type: String, properties: [String]) -> String {
    todo()
}

// ---------------------------------------------------------------------------
// The checks for your answers. There is nothing to change below.
// ---------------------------------------------------------------------------

check(1, "callSite") {
    let (text, line) = probe()
    expect(text, "probe():\(line)")
}

check(2, "firstExpression") {
    expect(firstExpression(in: "a + b")?.trimmedDescription, "a + b")
    expect(firstExpression(in: "f(1)")?.is(FunctionCallExprSyntax.self), true)
    expect(firstExpression(in: "let x = 1") == nil, true)
}

check(3, "stringified") {
    expect(stringified("a + b").description, #"(a + b, "a + b")"#)
    expect(stringified("name.count").description, #"(name.count, "name.count")"#)
}

check(4, "isPlainStringLiteral") {
    expect(isPlainStringLiteral(#""hello""#), true)
    expect(isPlainStringLiteral(#""hi \(name)""#), false)
    expect(isPlainStringLiteral("name"), false)
}

check(5, "urlProblem") {
    expect(urlProblem("https://swift.org"), nil)
    expect(urlProblem("swift.org"), "the URL has no scheme, such as https://")
    expect(urlProblem("https://a.com/my file"), "a URL cannot contain spaces")
    expect(urlProblem("my file"), "a URL cannot contain spaces")
}

check(6, "fixedURL") {
    expect(fixedURL("swift.org/a b"), "https://swift.org/a%20b")
    expect(fixedURL("ftp://x.org"), "ftp://x.org")
}

check(7, "stringValue") {
    expect(stringValue(#""abc""#), "abc")
    expect(stringValue("42"), nil)
}

check(8, "intValue") {
    expect(intValue("42"), 42)
    expect(intValue("1_000"), 1000)
    expect(intValue("count"), nil)
    expect(intValue(#""7""#), nil)
}

check(9, "argumentLabels") {
    expect(argumentLabels(of: #"#repeated("a", times: 3, separator: "-")"#), ["_", "times", "separator"])
    expect(argumentLabels(of: "#line"), [])
    expect(argumentLabels(of: "f(1)"), [])
}

check(10, "fourCharacterCode") {
    expect(fourCharacterCode("WAVE"), 0x5741_5645)
    expect(fourCharacterCode("abc"), nil)
    expect(fourCharacterCode("café"), nil)
}

let forecastSource = "func forecast(for city: String, days: Int, _ unit: String, completion: @escaping @Sendable (String) -> Void) {}"

check(11, "parameterNames") {
    expect(parameterNames(of: forecastSource), ["city", "days", "unit", "completion"])
    expect(parameterNames(of: "func run() {}"), [])
}

check(12, "forwardingArguments") {
    expect(forwardingArguments(of: "func f(for city: String, days: Int, _ unit: String) {}"), "for: city, days: days, unit")
    expect(forwardingArguments(of: "func run() {}"), "")
}

check(13, "completionValueType") {
    expect(completionValueType(of: forecastSource), "String")
    expect(completionValueType(of: "func f(done: ([Int]) -> Void) {}"), "[Int]")
    expect(completionValueType(of: "func f(count: Int) {}"), nil)
    expect(completionValueType(of: "func f(done: (Int, Int) -> Void) {}"), nil)
}

check(14, "caseNames") {
    let source = """
        enum Download {
            case waiting
            case running(percent: Int)
            case finished(path: String), failed
            var other: Int { 0 }
        }
        """
    expect(caseNames(in: source), ["waiting", "running", "finished", "failed"])
    expect(caseNames(in: "struct S {}"), [])
}

check(15, "caseCheck") {
    expect(caseCheck(for: "running"), "var isRunning: Bool { if case .running = self { return true }; return false }")
    // It must be valid Swift: parse it back and look for errors.
    let parsed = Parser.parse(source: caseCheck(for: "done"))
    expect(!parsed.hasError, "the member should parse without errors")
}

check(16, "settingAccessors") {
    expect(settingAccessors(key: "theme"), [#"get { storage["theme"] }"#, #"set { storage["theme"] = newValue }"#])
}

check(17, "canTakeSetting") {
    expect(canTakeSetting("var theme: String?"), true)
    expect(canTakeSetting("let theme: String?"), false)
    expect(canTakeSetting(#"var theme: String? = "dark""#), false)
    expect(canTakeSetting("func theme() {}"), false)
}

check(18, "storedProperties") {
    let source = """
        struct Point {
            var x: Int
            let y: Int, z: Int
            var length: Double { 0 }
            static let origin = Point(x: 0, y: 0, z: 0)
        }
        """
    expect(storedProperties(in: source), ["x", "y", "z"])
}

check(19, "descriptionExtension") {
    let text = descriptionExtension(type: "Point", properties: ["x", "y"])
    let expected = #"""
        extension Point: CustomStringConvertible {
            var description: String { "Point(x: \(x), y: \(y))" }
        }
        """#
    expect(text, expected)
    expect(!Parser.parse(source: text).hasError, "the extension should parse without errors")
}

// Used by check 1: returns what callSite() says, and the line it is on.
func probe() -> (String, Int) {
    (callSite(), #line)
}

finish()
