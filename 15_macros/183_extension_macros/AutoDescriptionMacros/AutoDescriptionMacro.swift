// The plug-in half of lesson 183: an extension macro.
//
// An extension macro returns whole extensions of the type. The compiler
// passes `protocols`: the conformances from the declaration that the type
// does not have yet. If the type already conforms, the list is empty, and
// the macro should add nothing, so it never clashes with your own code.

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct MacroError: Error, CustomStringConvertible {
    let description: String
}

public struct AutoDescriptionMacro: ExtensionMacro {
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard declaration.is(StructDeclSyntax.self) || declaration.is(ClassDeclSyntax.self) else {
            throw MacroError(description: "@AutoDescription works on structs and classes")
        }
        if protocols.isEmpty { return [] } // conforms already

        // Stored properties: `var` or `let`, not static, with no getter.
        var names: [String] = []
        for member in declaration.memberBlock.members {
            guard let variable = member.decl.as(VariableDeclSyntax.self),
                  !variable.modifiers.contains(where: { $0.name.tokenKind == .keyword(.static) }) else { continue }
            for binding in variable.bindings {
                if case .getter = binding.accessorBlock?.accessors { continue }
                if let accessors = binding.accessorBlock?.accessors, case .accessors(let list) = accessors,
                   list.contains(where: { $0.accessorSpecifier.tokenKind == .keyword(.get) }) { continue }
                if let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text {
                    names.append(name)
                }
            }
        }

        let typeName = type.trimmedDescription
        let fields = names.map { "\($0): \\(\($0))" }.joined(separator: ", ")
        let extensionDecl: DeclSyntax = """
            extension \(type.trimmed): CustomStringConvertible {
                var description: String { "\(raw: typeName)(\(raw: fields))" }
            }
            """
        return [extensionDecl.cast(ExtensionDeclSyntax.self)]
    }
}

@main
struct AutoDescriptionPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [AutoDescriptionMacro.self]
}
