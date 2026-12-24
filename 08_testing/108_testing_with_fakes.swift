// 108: Testing with fakes
//
// Code that reads the clock, the network or the disk is hard to test: the
// answer changes, or is slow. Describe what the code needs as a protocol, and
// pass it in (dependency injection). The real program passes the real thing;
// a test passes a fake that it controls, and can also record what the code
// asked of it.
//
// Run: ./run 108

import Foundation
import Testing

// What the code needs, and nothing more.
protocol TimeSource {
    var now: Date { get }
}

protocol Mailer {
    func send(to address: String, text: String)
}

// The real ones, used by the program.
struct SystemClock: TimeSource {
    var now: Date { Date() }
}

struct ConsoleMailer: Mailer {
    func send(to address: String, text: String) {
        print("to \(address): \(text)")
    }
}

// The code under test receives its dependencies in init.
struct Reminder {
    let clock: any TimeSource
    let mailer: any Mailer

    // Sends a reminder if the due date is less than a day away, and says
    // whether it did.
    func remind(_ address: String, about task: String, due: Date) -> Bool {
        let hoursLeft = due.timeIntervalSince(clock.now) / 3600
        guard hoursLeft >= 0, hoursLeft < 24 else { return false }
        mailer.send(to: address, text: "\(task) is due in \(Int(hoursLeft)) hours")
        return true
    }
}

// A fake clock: always the time the test chose.
struct FixedClock: TimeSource {
    let now: Date
}

// A fake mailer that sends nothing and remembers what it was asked to send.
// It is a class, so the test can read what Reminder's copy recorded.
final class MailerSpy: Mailer {
    private(set) var sent: [(address: String, text: String)] = []

    func send(to address: String, text: String) {
        sent.append((address, text))
    }
}

let start = Date(timeIntervalSince1970: 1_800_000_000)

@Test func remindsWhenDueSoon() {
    let mailer = MailerSpy()
    let reminder = Reminder(clock: FixedClock(now: start), mailer: mailer)

    let sent = reminder.remind("ada@example.com", about: "Report",
                               due: start.addingTimeInterval(5 * 3600))

    #expect(sent)
    #expect(mailer.sent.count == 1)
    #expect(mailer.sent.first?.text == "Report is due in 5 hours")
}

@Test(arguments: [-1.0, 24, 100]) // hours from now
func staysQuietOtherwise(hours: Double) {
    let mailer = MailerSpy()
    let reminder = Reminder(clock: FixedClock(now: start), mailer: mailer)
    #expect(!reminder.remind("ada@example.com", about: "Report",
                             due: start.addingTimeInterval(hours * 3600)))
    #expect(mailer.sent.isEmpty)
}

// The program itself would build it like this:
// Reminder(clock: SystemClock(), mailer: ConsoleMailer())

// A fake must provide everything in the protocol.
// struct BrokenClock: TimeSource {} // ERROR: type 'BrokenClock' does not conform to protocol 'TimeSource'

// TRY IT: add a test that a task due in exactly 23.5 hours says "23 hours".
// Is that what a user would want?
