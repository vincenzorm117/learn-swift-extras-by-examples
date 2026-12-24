// 008: Building and reading URLs with URLComponents
//
// Gluing a URL together with string interpolation goes wrong as soon as a
// value holds a space, "&" or "?". URLComponents builds the URL from parts and
// escapes each part correctly. It also takes an existing URL apart.
//
// Run: ./run 8

import Foundation

var parts = URLComponents()
parts.scheme = "https"
parts.host = "example.com"
parts.path = "/search"
parts.queryItems = [
    URLQueryItem(name: "q", value: "fish & chips"),
    URLQueryItem(name: "page", value: "2"),
]
let url = parts.url!
print(url) // https://example.com/search?q=fish%20%26%20chips&page=2

// Taking a URL apart.
let link = URLComponents(string: "https://user@shop.example.com:8080/items/42?color=red&size=M#reviews")!
print(link.host!, link.port!, link.path) // shop.example.com 8080 /items/42
print(link.user!, link.fragment!) // user reviews
for item in link.queryItems ?? [] {
    print(item.name, "=", item.value ?? "") // color = red, then size = M
}

// The query items come back decoded.
let search = URLComponents(url: url, resolvingAgainstBaseURL: false)!
print(search.queryItems!.first { $0.name == "q" }!.value!) // fish & chips

// URL itself can read the same parts.
print(url.host()!, url.path()) // example.com /search

// Text that cannot be a URL gives nil.
print(URLComponents(string: "http://[bad") as Any) // nil

// TRY IT: build a URL for a map search with "lat" and "lon" query items.
