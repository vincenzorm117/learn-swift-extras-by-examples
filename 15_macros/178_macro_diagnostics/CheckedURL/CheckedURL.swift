// The library half of lesson 178.

import Foundation

/// A URL from a string literal that is checked while the program compiles,
/// so the result needs no `!` and cannot be nil.
@freestanding(expression)
public macro url(_ text: String) -> URL =
    #externalMacro(module: "CheckedURLMacros", type: "URLMacro")
