// The library half of lesson 177: the declaration that programs see.
//
// `#externalMacro` says where the code for the macro lives: in which plug-in
// module, and which type inside it. The declaration gives the macro its name
// and its signature, just like a function.

/// Gives back the value of the expression and the source code that made it.
/// `#stringify(a + b)` becomes `(a + b, "a + b")`.
@freestanding(expression)
public macro stringify<T>(_ value: T) -> (T, String) =
    #externalMacro(module: "StringifyMacros", type: "StringifyMacro")
