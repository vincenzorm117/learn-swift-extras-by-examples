// The plug-in half of lesson 178: a macro that reports mistakes.
//
// There are two ways to report a problem. Throwing an error is the quick one:
// the expansion stops and the error's text is shown at the macro. For more
// control, context.diagnose takes a Diagnostic: which node to underline, a
// message with a severity, and fix-its, edits that the editor can apply for
// you.

import SwiftCompilerPlugin
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

// An error to throw. Its description is what the compiler shows.
struct MacroError: Error, CustomStringConvertible {
    let description: String
}

// A diagnostic message: text, a unique ID, and how serious it is.
struct URLProblem: DiagnosticMessage {
    let message: String
    let id: String
    var diagnosticID: MessageID { MessageID(domain: "CheckedURLMacros", id: id) }
    var severity: DiagnosticSeverity { .error }
}

// The text that labels a fix-it in an editor.
struct URLFix: FixItMessage {
    let message: String
    var fixItID: MessageID { MessageID(domain: "CheckedURLMacros", id: message) }
}

public struct URLMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        // The macro can only check text it can see, so it must be a plain
        // literal: no variables, no interpolation.
        guard let literal = node.arguments.first?.expression.as(StringLiteralExprSyntax.self),
              let text = literal.representedLiteralValue else {
            throw MacroError(description: "#url needs a string literal, with no interpolation")
        }

        if text.contains(" ") {
            // Underline the literal, and offer to replace it with a fixed one.
            let fixed = text.replacingOccurrences(of: " ", with: "%20")
            context.diagnose(Diagnostic(
                node: literal,
                message: URLProblem(message: "a URL cannot contain spaces", id: "spaces"),
                fixIt: FixIt(
                    message: URLFix(message: "replace spaces with %20"),
                    changes: [.replace(oldNode: Syntax(literal), newNode: Syntax(StringLiteralExprSyntax(content: fixed)))]
                )
            ))
            return "URL(filePath: \"/\")" // something of the right type, so compiling can go on
        }

        if !text.contains("://") {
            context.diagnose(Diagnostic(
                node: literal,
                message: URLProblem(message: "the URL has no scheme, such as https://", id: "scheme"),
                fixIt: FixIt(
                    message: URLFix(message: "add https://"),
                    changes: [.replace(oldNode: Syntax(literal), newNode: Syntax(StringLiteralExprSyntax(content: "https://" + text)))]
                )
            ))
            return "URL(filePath: \"/\")"
        }

        // All checks passed, so this `!` can never fail.
        return "URL(string: \(literal))!"
    }
}

@main
struct CheckedURLPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [URLMacro.self]
}

// String has no replacingOccurrences without Foundation, which a plug-in
// does not need for this.
extension String {
    func replacingOccurrences(of target: Character, with replacement: String) -> String {
        var result = ""
        for character in self {
            if character == target { result += replacement } else { result.append(character) }
        }
        return result
    }
}
