// The plug-in half of lesson 179: reading a macro's arguments.
//
// node.arguments is the list as written, each with an optional label and an
// expression. The macro sees syntax: "3" is an integer literal token, and a
// variable is just a name. It can compute only with literals, whose values
// are written right there in the code.

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct MacroError: Error, CustomStringConvertible {
    let description: String
}

// The value of a string literal argument, if it is one with no interpolation.
func stringValue(_ expression: ExprSyntax) -> String? {
    expression.as(StringLiteralExprSyntax.self)?.representedLiteralValue
}

// The value of an integer literal argument, such as 3 or 1_000.
func intValue(_ expression: ExprSyntax) -> Int? {
    guard let literal = expression.as(IntegerLiteralExprSyntax.self) else { return nil }
    return Int(literal.literal.text.filter { $0 != "_" })
}

public struct FourCharacterCodeMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        guard let argument = node.arguments.first, let text = stringValue(argument.expression) else {
            throw MacroError(description: "#fourCharacterCode needs a string literal")
        }
        let bytes = Array(text.utf8)
        guard bytes.count == 4, text.unicodeScalars.allSatisfy(\.isASCII) else {
            throw MacroError(description: "\"\(text)\" is not four ASCII characters")
        }
        let code = bytes.reduce(UInt32(0)) { $0 << 8 | UInt32($1) }
        // The program gets a plain number; the work is done already.
        return "\(raw: "0x" + String(code, radix: 16)) as UInt32"
    }
}

public struct RepeatedMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        // Find each argument by its label. The first has none.
        var text: String?
        var times: Int?
        var separator = "" // the declared default: see below
        for argument in node.arguments {
            switch argument.label?.text {
            case nil: text = stringValue(argument.expression)
            case "times": times = intValue(argument.expression)
            case "separator":
                guard let value = stringValue(argument.expression) else {
                    throw MacroError(description: "separator must be a string literal")
                }
                separator = value
            default: break
            }
        }
        guard let text else { throw MacroError(description: "the text must be a string literal") }
        guard let times, times >= 0 else {
            throw MacroError(description: "times must be an integer literal, 0 or more")
        }
        let result = Array(repeating: text, count: times).joined(separator: separator)
        return "\(literal: result)"
    }
}

// A default value in the declaration lets the caller leave an argument out,
// but the macro sees only what was written: when `separator` is missing it is
// simply not in node.arguments, so the code above starts with "" itself.

@main
struct CompileTimePlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        FourCharacterCodeMacro.self,
        RepeatedMacro.self,
    ]
}
