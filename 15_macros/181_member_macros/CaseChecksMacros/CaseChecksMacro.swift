// The plug-in half of lesson 181: a member macro.
//
// A member macro gets the type's declaration, can read everything inside it,
// and returns new members to add. This one finds every enum case, including
// several written on one line, and writes a property for each.

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct MacroError: Error, CustomStringConvertible {
    let description: String
}

public struct CaseChecksMacro: MemberMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard declaration.is(EnumDeclSyntax.self) else {
            throw MacroError(description: "@CaseChecks only works on an enum")
        }

        // Members are a list of declarations; `case a, b` is one declaration
        // holding two elements.
        let names = declaration.memberBlock.members
            .compactMap { $0.decl.as(EnumCaseDeclSyntax.self) }
            .flatMap { $0.elements.map(\.name.text) }

        var members: [DeclSyntax] = names.map { name in
            let property = "is" + name.prefix(1).uppercased() + name.dropFirst()
            return """
            var \(raw: property): Bool {
                if case .\(raw: name) = self { return true }
                return false
            }
            """
        }
        members.append("static var caseNames: [String] { \(literal: names) }")
        return members
    }
}

@main
struct CaseChecksPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [CaseChecksMacro.self]
}
