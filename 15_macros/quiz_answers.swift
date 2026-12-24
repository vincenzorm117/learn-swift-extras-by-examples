// Worked answers for quiz 15: Macros
//
// There is often more than one good answer. If the checks pass, yours is fine.
//
// A macro is hard to test inside a quiz, since it must be a separate plug-in.
// So these challenges do the work a macro does, with the same library:
// SwiftParser turns source text into a syntax tree, SwiftSyntax lets you
// read it, and SwiftSyntaxBuilder writes new code by interpolation.

import SwiftParser
import SwiftSyntax
import SwiftSyntaxBuilder

// 1. Return "FUNCTION:LINE" for the place this function is called from. Use
// default values, as lesson 176 does. (Lesson 176)
func callSite(function: String = #function, line: Int = #line) -> String {
    "\(function):\(line)"
}

// 2. Parse the source and return its first statement as an expression, or
// nil if it is not one. Parser.parse(source:) gives a SourceFileSyntax.
// (Lesson 177)
func firstExpression(in source: String) -> ExprSyntax? {
    guard let item = Parser.parse(source: source).statements.first?.item else { return nil }
    return Syntax(item).as(ExprSyntax.self)
}

// 3. Do what #stringify does: turn `a + b` into `(a + b, "a + b")`.
// (Lesson 177)
func stringified(_ expression: ExprSyntax) -> ExprSyntax {
    "(\(expression), \(literal: expression.trimmedDescription))"
}

// 4. Is the expression a string literal with no interpolation? (Lesson 178)
func isPlainStringLiteral(_ expression: ExprSyntax) -> Bool {
    expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue != nil
}

// 5. Check a URL as #url does: return "a URL cannot contain spaces" or "the
// URL has no scheme, such as https://", in that order, or nil if it is fine.
// (Lesson 178)
func urlProblem(_ text: String) -> String? {
    if text.contains(" ") { return "a URL cannot contain spaces" }
    if !text.contains("://") { return "the URL has no scheme, such as https://" }
    return nil
}

// 6. Apply #url's fix-its: spaces become %20, and "https://" is added in
// front if there is no "://". (Lesson 178)
func fixedURL(_ text: String) -> String {
    var result = text.split(separator: " ", omittingEmptySubsequences: false).joined(separator: "%20")
    if !result.contains("://") { result = "https://" + result }
    return result
}

// 7. The value of a string literal expression, or nil. (Lesson 179)
func stringValue(_ expression: ExprSyntax) -> String? {
    expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue
}

// 8. The value of an integer literal expression such as 42 or 1_000, or nil.
// (Lesson 179)
func intValue(_ expression: ExprSyntax) -> Int? {
    guard let literal = expression.as(IntegerLiteralExprSyntax.self) else { return nil }
    return Int(literal.literal.text.filter { $0 != "_" })
}

// 9. Return the labels of a macro use's arguments, with "_" for none:
// `#repeated("a", times: 3)` gives ["_", "times"]. (Lesson 179)
func argumentLabels(of source: String) -> [String] {
    guard let macro = firstExpression(in: source)?.as(MacroExpansionExprSyntax.self) else { return [] }
    return macro.arguments.map { $0.label?.text ?? "_" }
}

// 10. Pack four ASCII characters into a UInt32, first character in the top
// byte, or return nil if it is not exactly four ASCII characters.
// (Lesson 179)
func fourCharacterCode(_ text: String) -> UInt32? {
    guard text.unicodeScalars.count == 4, text.unicodeScalars.allSatisfy(\.isASCII) else { return nil }
    return text.utf8.reduce(0) { $0 << 8 | UInt32($1) }
}

// 11. Parse a function declaration and return its parameters' inside names
// (the second name if there is one). (Lesson 180)
func parameterNames(of source: String) -> [String] {
    guard let item = Parser.parse(source: source).statements.first?.item,
          let function = Syntax(item).as(FunctionDeclSyntax.self) else { return [] }
    return function.signature.parameterClause.parameters.map { ($0.secondName ?? $0.firstName).text }
}

// 12. Return the arguments that pass each parameter on, as @AddAsync writes
// them: "for: city, days: days", or just "city" for a parameter labelled _.
// (Lesson 180)
func forwardingArguments(of source: String) -> String {
    guard let item = Parser.parse(source: source).statements.first?.item,
          let function = Syntax(item).as(FunctionDeclSyntax.self) else { return "" }
    return function.signature.parameterClause.parameters.map { parameter in
        let label = parameter.firstName.text
        let name = (parameter.secondName ?? parameter.firstName).text
        return label == "_" ? name : "\(label): \(name)"
    }.joined(separator: ", ")
}

// 13. Return the type of the value a completion handler receives, given the
// whole function: for `completion: @escaping (Int) -> Void` that is "Int".
// Return nil if the last parameter is not such a handler. (Lesson 180)
func completionValueType(of source: String) -> String? {
    guard let item = Parser.parse(source: source).statements.first?.item,
          let function = Syntax(item).as(FunctionDeclSyntax.self),
          let last = function.signature.parameterClause.parameters.last else { return nil }
    let type = last.type.as(AttributedTypeSyntax.self)?.baseType ?? last.type
    guard let functionType = type.as(FunctionTypeSyntax.self),
          functionType.parameters.count == 1 else { return nil }
    return functionType.parameters.first?.type.trimmedDescription
}

// 14. Return the names of an enum's cases, in order, including several on
// one line. (Lesson 181)
func caseNames(in source: String) -> [String] {
    guard let item = Parser.parse(source: source).statements.first?.item,
          let enumDecl = Syntax(item).as(EnumDeclSyntax.self) else { return [] }
    return enumDecl.memberBlock.members
        .compactMap { $0.decl.as(EnumCaseDeclSyntax.self) }
        .flatMap { $0.elements.map(\.name.text) }
}

// 15. Return the member @CaseChecks writes for one case, on one line:
// "var isRunning: Bool { if case .running = self { return true }; return false }"
// (Lesson 181)
func caseCheck(for name: String) -> String {
    let property = "is" + name.prefix(1).uppercased() + name.dropFirst()
    return "var \(property): Bool { if case .\(name) = self { return true }; return false }"
}

// 16. Return the two accessors @Setting writes for a key. (Lesson 182)
func settingAccessors(key: String) -> [String] {
    ["get { storage[\"\(key)\"] }", "set { storage[\"\(key)\"] = newValue }"]
}

// 17. Can @Setting be used on this property? It must be a `var`, with no
// starting value. (Lesson 182)
func canTakeSetting(_ source: String) -> Bool {
    guard let item = Parser.parse(source: source).statements.first?.item,
          let variable = Syntax(item).as(VariableDeclSyntax.self),
          let binding = variable.bindings.first else { return false }
    return variable.bindingSpecifier.tokenKind == .keyword(.var) && binding.initializer == nil
}

// 18. Return the names of a struct's stored properties: leave out static
// ones and computed ones (those with a getter). (Lesson 183)
func storedProperties(in source: String) -> [String] {
    guard let item = Parser.parse(source: source).statements.first?.item,
          let structDecl = Syntax(item).as(StructDeclSyntax.self) else { return [] }
    var names: [String] = []
    for member in structDecl.memberBlock.members {
        guard let variable = member.decl.as(VariableDeclSyntax.self),
              !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) }) else { continue }
        for binding in variable.bindings where binding.accessorBlock == nil {
            if let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text {
                names.append(name)
            }
        }
    }
    return names
}

// 19. Write the extension @AutoDescription adds, as source text, on one line
// each: for Point with x and y,
//     extension Point: CustomStringConvertible {
//         var description: String { "Point(x: \(x), y: \(y))" }
//     }
// (Lesson 183)
func descriptionExtension(type: String, properties: [String]) -> String {
    let fields = properties.map { "\($0): \\(\($0))" }.joined(separator: ", ")
    return """
        extension \(type): CustomStringConvertible {
            var description: String { "\(type)(\(fields))" }
        }
        """
}
