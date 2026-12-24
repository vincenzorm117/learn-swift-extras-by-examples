// 037: Reading decoding errors
//
// When decoding fails, the error is a DecodingError that says what went wrong
// and where. Its context has a coding path, the keys and array positions
// leading to the problem, and a description. Printing these makes bad JSON
// much quicker to fix than a plain "could not decode".
//
// Run: ./run 37

import Foundation

struct Item: Decodable {
    var name: String
    var price: Double
}

struct Order: Decodable {
    var id: Int
    var items: [Item]
}

func explain(_ json: String) {
    do {
        let order = try JSONDecoder().decode(Order.self, from: Data(json.utf8))
        print("ok: order \(order.id) with \(order.items.count) items")
    } catch let error as DecodingError {
        switch error {
        case .keyNotFound(let key, let context):
            print("missing key '\(key.stringValue)' at \(path(context))")
        case .typeMismatch(let type, let context):
            print("expected \(type) at \(path(context))")
        case .valueNotFound(let type, let context):
            print("null where a \(type) should be, at \(path(context))")
        case .dataCorrupted(let context):
            print("bad data: \(context.debugDescription)")
        @unknown default:
            print("other decoding error")
        }
    } catch {
        print("not a decoding error: \(error)")
    }
}

// The path: keys by name, array positions as "Index N".
func path(_ context: DecodingError.Context) -> String {
    let keys = context.codingPath.map(\.stringValue)
    return keys.isEmpty ? "the top" : keys.joined(separator: ".")
}

explain(#"{"id": 1, "items": [{"name": "pen", "price": 1.5}]}"#) // ok: order 1 with 1 items
explain(#"{"id": 1, "items": [{"name": "pen"}]}"#) // missing key 'price' at items.Index 0
explain(#"{"id": "one", "items": []}"#) // expected Int at id
explain(#"{"id": 1, "items": [{"name": null, "price": 2}]}"#) // null where a String should be, at items.Index 0.name
explain(#"{"id": 1, "items": [}"#) // bad data: The given data was not valid JSON.

// TRY IT: decode an order whose "items" is an object, not an array. Which case
// is it?
