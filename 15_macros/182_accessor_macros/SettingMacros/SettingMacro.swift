// The plug-in half of lesson 182: an accessor macro.
//
// An accessor macro gets a property's declaration and returns accessors for
// it. A stored property that gains a getter becomes a computed one, so it
// holds no value of its own: here the value lives in a dictionary instead.

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct MacroError: Error, CustomStringConvertible {
    let description: String
}

public struct SettingMacro: AccessorMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        guard let variable = declaration.as(VariableDeclSyntax.self),
              variable.bindingSpecifier.tokenKind == .keyword(.var),
              let binding = variable.bindings.first,
              let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text else {
            throw MacroError(description: "@Setting needs a 'var' property")
        }
        // Accessors and a starting value cannot go together.
        if binding.initializer != nil {
            throw MacroError(description: "@Setting properties cannot have a starting value")
        }

        // The key: the attribute's argument if there is one, else the name.
        var key = name
        if case .argumentList(let arguments) = node.arguments,
           let literal = arguments.first?.expression.as(StringLiteralExprSyntax.self),
           let value = literal.representedLiteralValue {
            key = value
        }

        return [
            "get { storage[\(literal: key)] }",
            "set { storage[\(literal: key)] = newValue }",
        ]
    }
}

@main
struct SettingPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [SettingMacro.self]
}
