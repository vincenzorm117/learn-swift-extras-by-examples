// 100: #expect and #require
//
// #expect records a failure and lets the test carry on, so one run can report
// several problems. #require stops the test at the first failure: use it when
// the rest of the test makes no sense without it. `try #require(optional)`
// also unwraps an optional, so the test needs `throws`.
// This lesson fails on purpose: the last test shows what a failure looks like.
//
// Run: ./run 100

import Testing

struct Item {
    let name: String
    let price: Int // in cents
}

let catalogue = [
    Item(name: "pen", price: 150),
    Item(name: "notebook", price: 400),
]

func find(_ name: String) -> Item? {
    catalogue.first { $0.name == name }
}

func total(_ names: [String]) -> Int {
    names.compactMap(find).reduce(0) { $0 + $1.price }
}

@Test func findsAnItem() throws {
    // If find returns nil, the test stops here with a clear message.
    let pen = try #require(find("pen"))
    #expect(pen.price == 150) // pen is a plain Item, not optional
}

@Test func missingItem() {
    #expect(find("stapler") == nil)
}

@Test func requireACondition() throws {
    try #require(!catalogue.isEmpty) // no point going on with no items
    #expect(catalogue.count == 2)
}

// Issue.record fails the test with your own message, for checks that do not
// fit in one expression.
@Test func pricesArePositive() {
    for item in catalogue where item.price <= 0 {
        Issue.record("\(item.name) has price \(item.price)")
    }
}

// This test fails on purpose. The report shows the expression, then the
// value of each part of it:
// Expectation failed: total(["pen", "pen"]) == 250
// total(["pen", "pen"]) == 250 → false
//   total(["pen", "pen"]) → 300
@Test func deliberatelyFails() {
    #expect(total(["pen", "pen"]) == 250)
    #expect(total([]) == 0) // still checked: #expect does not stop the test
}

// #require throws, so the test function must be marked throws.
// @Test func noThrows() { let pen = try #require(find("pen")) } // ERROR: errors thrown from here are not handled

// TRY IT: change the failing #expect into a #require and add a print() after
// it. Is the print still reached?
