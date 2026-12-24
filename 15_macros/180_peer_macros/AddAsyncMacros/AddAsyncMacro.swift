// The plug-in half of lesson 180: a peer macro.
//
// A peer macro gets the declaration it is attached to and returns new
// declarations to put beside it. It cannot change the original. This one
// reads a function's parameters and writes an async twin that waits for the
// completion handler with a continuation (lesson 068).

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct MacroError: Error, CustomStringConvertible {
    let description: String
}

public struct AddAsyncMacro: PeerMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let function = declaration.as(FunctionDeclSyntax.self) else {
            throw MacroError(description: "@AddAsync can only be attached to a function")
        }
        let parameters = function.signature.parameterClause.parameters

        // The last parameter must be a function type taking one value, possibly
        // with attributes such as @escaping and @Sendable in front.
        guard let handler = parameters.last,
              let handlerType = (handler.type.as(AttributedTypeSyntax.self)?.baseType ?? handler.type)
                  .as(FunctionTypeSyntax.self),
              handlerType.parameters.count == 1,
              let resultType = handlerType.parameters.first?.type else {
            throw MacroError(description: "@AddAsync needs a last parameter like completion: @escaping (Value) -> Void")
        }

        // Every parameter but the handler, as written: "for name: String".
        let kept = parameters.dropLast()
        let parameterList = kept
            .map { $0.with(\.trailingComma, nil).trimmedDescription }
            .joined(separator: ", ")

        // The arguments to pass them on: "for: name", or just "name" for "_".
        let argumentList = kept.map { parameter in
            let label = parameter.firstName.text
            let name = (parameter.secondName ?? parameter.firstName).text
            return label == "_" ? name : "\(label): \(name)"
        }.joined(separator: ", ")

        let name = function.name.text
        return [
            """
            func \(raw: name)(\(raw: parameterList)) async -> \(resultType.trimmed) {
                await withCheckedContinuation { continuation in
                    \(raw: name)(\(raw: argumentList)) { continuation.resume(returning: $0) }
                }
            }
            """
        ]
    }
}

@main
struct AddAsyncPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [AddAsyncMacro.self]
}
