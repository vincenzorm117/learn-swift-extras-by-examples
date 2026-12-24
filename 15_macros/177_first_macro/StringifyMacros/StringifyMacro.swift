// The plug-in half of lesson 177: the code that runs inside the compiler.
//
// The compiler hands the macro the syntax tree of the place where it was used,
// and the macro returns new syntax to put there. It never sees values, only
// source code, because it runs while the program is being compiled.

import SwiftCompilerPlugin
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

public struct StringifyMacro: ExpressionMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) -> ExprSyntax {
        // node is the whole `#stringify(...)`; its first argument is the
        // expression we were given. The declaration promises exactly one.
        let argument = node.arguments.first!.expression

        // Build the result by writing Swift source. Interpolating a syntax node
        // inserts its code; `literal:` turns it into a quoted string.
        return "(\(argument), \(literal: argument.trimmedDescription))"
    }
}

// Every plug-in has one entry point that lists the macros it provides.
@main
struct StringifyPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        StringifyMacro.self,
    ]
}
