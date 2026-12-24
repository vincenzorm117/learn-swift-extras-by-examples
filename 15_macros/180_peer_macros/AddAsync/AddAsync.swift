// The library half of lesson 180.
//
// An attached macro is written as an attribute, @AddAsync, on a declaration.
// `peer` means it adds new declarations next to that one. `names: overloaded`
// tells the compiler what it adds: more functions with the same name.

/// Adds an async version of a function whose last parameter is a completion
/// handler taking one value.
@attached(peer, names: overloaded)
public macro AddAsync() = #externalMacro(module: "AddAsyncMacros", type: "AddAsyncMacro")
