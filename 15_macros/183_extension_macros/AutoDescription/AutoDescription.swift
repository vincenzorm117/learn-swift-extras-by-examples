// The library half of lesson 183. An extension macro adds an extension to
// the type; `conformances:` names the protocols it may add, and `names:` the
// members it adds.

/// Adds CustomStringConvertible, with a description listing the stored
/// properties: Point(x: 1, y: 2).
@attached(extension, conformances: CustomStringConvertible, names: named(description))
public macro AutoDescription() =
    #externalMacro(module: "AutoDescriptionMacros", type: "AutoDescriptionMacro")
