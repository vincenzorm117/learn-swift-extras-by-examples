// 172: Privacy in logs
//
// The system log can be read by other tools on the machine, and is included
// in bug reports, so os.Logger hides values by default. Interpolated strings
// and objects are stored as <private>; numbers and booleans are public. Mark
// each value with `privacy:` to choose. A hashed value can still be matched
// between lines without showing what it was. Watch it with
//     log stream --predicate 'subsystem == "learn-swift-extras"'
//
// Run: ./run 172

import Foundation
import OSLog

let logger = Logger(subsystem: "learn-swift-extras", category: "lesson172")

let email = "ada@example.com"
let attempts = 2

logger.info("sign-in for \(email), attempt \(attempts)")
logger.info("sign-in for \(email, privacy: .public)")
logger.info("sign-in for \(email, privacy: .private(mask: .hash))")
logger.info("attempts: \(attempts, privacy: .private)")

// Formatting options sit beside privacy.
let seconds = 1.23456
logger.info("took \(seconds, format: .fixed(precision: 2), privacy: .public) s")

let store = try OSLogStore(scope: .currentProcessIdentifier)
let ours = NSPredicate(format: "subsystem == 'learn-swift-extras'")
for case let entry as OSLogEntryLog in try store.getEntries(matching: ours) {
    print(entry.composedMessage)
}
// sign-in for <private>, attempt 2
// sign-in for ada@example.com
// sign-in for <mask.hash: '...'>  (a hash that changes from boot to boot)
// attempts: <private>
// took 1.23 s

// While you develop, set OS_ACTIVITY_DT_MODE=1 to see lines on standard
// error, private values included: OS_ACTIVITY_DT_MODE=1 ./run 172
// Never mark secrets such as passwords or tokens public: leave them out.

// TRY IT: log a user ID as .private(mask: .hash) twice. Do the two hashes
// match?
