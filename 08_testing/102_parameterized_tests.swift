// 102: One test, many inputs: arguments
//
// @Test(arguments: ...) runs the test once for each element, passing it in as
// a parameter. Each run is reported on its own, so a failure names the input
// that caused it. Two collections of arguments give every combination; zip
// them to pair them up instead.
// This lesson fails on purpose: one input of the last test is wrong.
//
// Run: ./run 102

import Testing

func isLeapYear(_ year: Int) -> Bool {
    (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
}

@Test(arguments: [2000, 2024, 1996])
func leapYears(year: Int) {
    #expect(isLeapYear(year))
}

@Test(arguments: [1900, 2023, 2100])
func ordinaryYears(year: Int) {
    #expect(!isLeapYear(year))
}

// Pairs of input and expected output, kept together with zip.
func initials(_ name: String) -> String {
    String(name.split(separator: " ").compactMap(\.first))
}

@Test(arguments: zip(["Ada Lovelace", "Grace Brewster Hopper", "Plato"],
                     ["AL", "GBH", "P"]))
func makesInitials(name: String, expected: String) {
    #expect(initials(name) == expected)
}

// Two collections without zip: 2 x 3 = 6 runs, one for each combination.
@Test(arguments: [1, 2], [10, 20, 30])
func additionCommutes(a: Int, b: Int) {
    #expect(a + b == b + a)
}

// This test fails on purpose: 1700 is not a leap year, and the report says
// which argument failed:
// Test leapYearsWithAMistake(year:) recorded an issue with 1 argument year → 1700
@Test(arguments: [1600, 1700, 2000])
func leapYearsWithAMistake(year: Int) {
    #expect(isLeapYear(year))
}

// The parameter list must match the arguments: one collection, one parameter.
// @Test(arguments: [1, 2]) func noParameter() {} // ERROR: Attribute 'Test' cannot specify arguments when used with function 'noParameter()' because it does not take any

// TRY IT: give makesInitials a name with two spaces in a row. What do you
// expect, and what happens?
