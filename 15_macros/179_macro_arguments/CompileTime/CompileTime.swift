// The library half of lesson 179. A macro's parameters are declared like a
// function's: labels, types, and default values.

/// The four characters packed into a UInt32, as old Mac file types and audio
/// formats use: #fourCharacterCode("abcd") is 0x61626364.
@freestanding(expression)
public macro fourCharacterCode(_ text: String) -> UInt32 =
    #externalMacro(module: "CompileTimeMacros", type: "FourCharacterCodeMacro")

/// The text repeated `times` times, joined by `separator`, worked out while
/// compiling: #repeated("ab", times: 3, separator: "-") is "ab-ab-ab".
@freestanding(expression)
public macro repeated(_ text: String, times: Int, separator: String = "") -> String =
    #externalMacro(module: "CompileTimeMacros", type: "RepeatedMacro")
