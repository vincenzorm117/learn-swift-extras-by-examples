// 178: Macro diagnostics: errors and fix-its
//
// A macro sees the code it was given, so it can check it while the program
// compiles and report mistakes as compiler errors, underlined at the right
// place. Here #url turns a string literal into a URL, refusing ones it can see
// are wrong. A fix-it is an edit the macro suggests; editors offer to apply
// it. See CheckedURLMacros/URLMacro.swift for how each is reported.
//
// Run: ./run 178

import CheckedURL
import Foundation

let home = #url("https://www.swift.org/documentation/")
print(home.host() ?? "none") // www.swift.org
print(home.path())          // /documentation/

// No optional to unwrap: the check happened at compile time.
let api: URL = #url("https://api.example.com/v1")
print(api.appending(path: "users").absoluteString) // https://api.example.com/v1/users

// Each of these is refused while compiling, with the macro's own message.
// let spaced = #url("https://example.com/my file") // ERROR: a URL cannot contain spaces
// let bare = #url("example.com") // ERROR: the URL has no scheme, such as https://

// The macro cannot check what it cannot see, so it refuses anything that is
// not a literal. This message comes from a thrown error.
let site = "example.com"
// let built = #url("https://\(site)") // ERROR: #url needs a string literal, with no interpolation
print(URL(string: "https://\(site)")!.host() ?? "none") // example.com (checked at run time instead)

// TRY IT: add a check that the scheme is "https", with a fix-it that turns
// "http://" into "https://".
