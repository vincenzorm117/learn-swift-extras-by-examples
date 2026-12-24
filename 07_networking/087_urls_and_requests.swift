// 087: URLs and URLRequest
//
// Every HTTP call starts with a URL, and usually a URLRequest. The request
// holds everything about the call apart from the answer: the URL, the method
// (GET, POST, ...), headers, a body and a timeout. Building one sends
// nothing, so this lesson needs no network at all.
//
// Run: ./run 87

import Foundation

// URL(string:) returns nil for text that is not a valid URL.
let base = URL(string: "https://api.example.com/v1")!
print(base.host() ?? "")  // api.example.com
print(base.path())        // /v1

// appending(path:) adds path parts, and escapes what needs escaping.
let users = base.appending(path: "users")
print(users) // https://api.example.com/v1/users

// Query items are added with appending(queryItems:), which escapes spaces
// and other special characters for you.
let search = users.appending(queryItems: [
    URLQueryItem(name: "name", value: "Ada Lovelace"),
    URLQueryItem(name: "page", value: "2"),
])
print(search) // https://api.example.com/v1/users?name=Ada%20Lovelace&page=2

// URLComponents (lesson 008) takes a URL apart again.
let parts = URLComponents(url: search, resolvingAgainstBaseURL: false)!
print(parts.queryItems?.first?.value ?? "") // Ada Lovelace

// A URLRequest is a GET with no body unless you say otherwise.
var request = URLRequest(url: users)
print(request.httpMethod ?? "") // GET

request.httpMethod = "POST"
request.setValue("application/json", forHTTPHeaderField: "Content-Type")
request.setValue("Bearer secret-token", forHTTPHeaderField: "Authorization")
request.httpBody = Data(#"{"name":"Ada"}"#.utf8)
request.timeoutInterval = 10 // seconds to wait for data before giving up

print(request.httpMethod ?? "")                            // POST
print(request.value(forHTTPHeaderField: "content-type") ?? "") // application/json: names ignore case
print(request.allHTTPHeaderFields?.count ?? 0)             // 2
print(String(decoding: request.httpBody ?? Data(), as: UTF8.self)) // {"name":"Ada"}

// A URLRequest is a struct: a copy can be changed without touching the
// original.
var copy = request
copy.httpMethod = "PUT"
print(request.httpMethod ?? "", copy.httpMethod ?? "") // POST PUT

// The request's URL is optional, as URLRequest can be made in other ways.
// let host: String = request.url.host() // ERROR: value of optional type 'URL?' must be unwrapped to refer to member 'host' of wrapped base type 'URL'

// TRY IT: build a DELETE request for users/42, with an "Accept:
// application/json" header.
