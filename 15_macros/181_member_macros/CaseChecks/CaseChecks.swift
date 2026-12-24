// The library half of lesson 181. A member macro adds members inside the
// type it is attached to. `names: arbitrary` says their names depend on the
// code, here on the names of the cases.

/// Adds `isX` for each case `x` of an enum, and `caseNames`.
@attached(member, names: arbitrary)
public macro CaseChecks() = #externalMacro(module: "CaseChecksMacros", type: "CaseChecksMacro")
