// 105: Traits and tags
//
// Traits are extra settings passed to @Test or @Suite after its name. A tag
// marks tests that belong together, such as slow ones, so that tools can show
// or run them as a group. .timeLimit fails a test that runs too long, .bug
// links a test to an issue, and .serialized runs a suite's tests one at a
// time.
//
// Run: ./run 105

import Testing

// A tag is a static property on Tag, marked @Tag.
extension Tag {
    @Tag static var parsing: Self
    @Tag static var slow: Self
}

func parseDuration(_ text: String) -> Int? { // "1h30m" -> 90 minutes
    var minutes = 0
    var number = 0
    for character in text {
        if let digit = character.wholeNumberValue {
            number = number * 10 + digit
        } else if character == "h" {
            minutes += number * 60
            number = 0
        } else if character == "m" {
            minutes += number
            number = 0
        } else {
            return nil
        }
    }
    return number == 0 ? minutes : nil // a number with no unit is a mistake
}

@Test(.tags(.parsing))
func hoursAndMinutes() {
    #expect(parseDuration("1h30m") == 90)
    #expect(parseDuration("45m") == 45)
}

@Test(.tags(.parsing), .bug("https://example.com/issues/12", "a bare number was accepted"))
func bareNumberIsRejected() {
    #expect(parseDuration("90") == nil)
}

// A tag on a suite applies to every test in it.
@Suite(.tags(.slow), .serialized)
struct LongRunning {
    @Test(.timeLimit(.minutes(1)))
    func manyDurations() {
        for hours in 0..<10_000 {
            #expect(parseDuration("\(hours)h") == hours * 60)
        }
    }

    @Test func emptyTextIsZero() {
        #expect(parseDuration("") == 0)
    }
}

// Tags are labels for people and tools: editors such as VS Code, with the
// Swift extension, can group and run tests by tag. On the command line,
// --filter and --skip match test names instead. ./run passes extra arguments
// on to swift test, so this skips the slow suite and runs 2 tests:
//   ./run 105 --skip LongRunning

// A tag must be declared with @Tag before it is used.
// @Test(.tags(.network)) func offline() {} // ERROR: type 'Tag' has no member 'network'

// TRY IT: give LongRunning a time limit of its own, as a suite trait. Which
// limit applies when a test has one too?
