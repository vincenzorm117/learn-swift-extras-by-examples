// 101: Grouping tests in suites
//
// A type that holds @Test methods is a suite, and the report groups its tests
// under its name. @Suite("...") gives it a display name, and suites can be
// nested to make a tree. A struct is the usual choice: Swift Testing makes a
// fresh instance for every test, so tests cannot leak state into each other.
//
// Run: ./run 101

import Testing

struct Cart {
    private(set) var items: [String: Int] = [:] // name -> quantity

    mutating func add(_ name: String, quantity: Int = 1) {
        items[name, default: 0] += quantity
    }

    mutating func remove(_ name: String) {
        items[name] = nil
    }

    var count: Int { items.values.reduce(0, +) }
}

@Suite("Shopping cart")
struct CartTests {
    // A stored property, set up again for every test.
    var cart = Cart()

    @Test func startsEmpty() {
        #expect(cart.count == 0)
    }

    // A test method may be mutating: it changes only its own copy.
    @Test mutating func addingTwiceAddsUp() {
        cart.add("apple")
        cart.add("apple", quantity: 2)
        #expect(cart.items["apple"] == 3)
    }

    @Suite struct Removing {
        @Test func removesEveryUnit() {
            var cart = Cart()
            cart.add("pear", quantity: 4)
            cart.remove("pear")
            #expect(cart.count == 0)
        }

        @Test func removingSomethingMissingIsFine() {
            var cart = Cart()
            cart.remove("plum")
            #expect(cart.items.isEmpty)
        }
    }
}

// The report shows a line for each suite as well as each test:
// Suite "Shopping cart" passed after 0.001 seconds.
// Test run with 4 tests in 2 suites passed after 0.001 seconds.

// TRY IT: add a suite for a `clear()` method that empties the cart, and write
// it so that a test fails first, then make it pass.
