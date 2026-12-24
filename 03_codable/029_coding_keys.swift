// 029: CodingKeys: choosing the JSON names
//
// By default a property's JSON key is its Swift name. A nested enum called
// CodingKeys changes that: each case is a property, and its raw value is the
// key. A property left out of CodingKeys is not encoded or decoded at all, so
// it needs a default value.
//
// Run: ./run 29

import Foundation

struct Product: Codable {
    var id: Int
    var name: String
    var inStock: Bool
    var viewCount = 0 // not in the JSON: only used inside the app

    enum CodingKeys: String, CodingKey {
        case id = "product_id"
        case name = "title"
        case inStock = "in-stock"
        // no case for viewCount, so it is skipped
    }
}

let json = #"{"product_id": 7, "title": "Lamp", "in-stock": true}"#
var product = try JSONDecoder().decode(Product.self, from: Data(json.utf8))
print(product.id, product.name, product.inStock, product.viewCount) // 7 Lamp true 0

product.viewCount = 99
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
print(String(decoding: try encoder.encode(product), as: UTF8.self))
// {"in-stock":true,"product_id":7,"title":"Lamp"}: viewCount is not written

// A property left out of CodingKeys must have a default value, or Swift
// cannot make a value when decoding.
struct Broken: Decodable {
    var name: String
    // var secret: String // ERROR: type 'Broken' does not conform to protocol 'Decodable'

    enum CodingKeys: String, CodingKey {
        case name
    }
}

// TRY IT: rename `name` back to its default key by removing `= "title"`. Does
// the JSON above still decode?
