// 171: os.Logger: the system log
//
// On Apple platforms, the os module's Logger writes to the unified system
// log, which is fast, kept by the system, and searchable. A subsystem (often
// your bundle ID) and a category sort the lines. The lines do not appear in
// your terminal: watch them in another one with
//     log stream --level debug --predicate 'subsystem == "learn-swift-extras"'
// This program reads its own lines back with OSLogStore, to show them here.
//
// Run: ./run 171

import Foundation
import OSLog

let logger = Logger(subsystem: "learn-swift-extras", category: "lesson171")

logger.debug("debug: details while developing") // kept in memory only
logger.info("info: useful, not essential")
logger.notice("notice: the default level")       // logger.log(...) means this
logger.error("error: something failed")
logger.fault("fault: a bug in this program")

// Numbers and other simple values are interpolated as usual.
let files = 3
logger.notice("copied \(files) files")

// OSLogStore reads the log. This process may read its own entries.
let store = try OSLogStore(scope: .currentProcessIdentifier)
let ours = NSPredicate(format: "subsystem == 'learn-swift-extras'")
for case let entry as OSLogEntryLog in try store.getEntries(matching: ours) {
    print(entry.level.rawValue, entry.category, entry.composedMessage)
}
// 2 lesson171 info: useful, not essential
// 3 lesson171 notice: the default level
// 4 lesson171 error: something failed
// 5 lesson171 fault: a bug in this program
// 3 lesson171 copied 3 files
// (debug lines are not stored, so they are missing; `log stream --level
// debug` shows them while the program runs)

// Unlike swift-log, the message must be a literal with interpolations, so the
// system can store the fixed part once and the values apart.
let text = "built elsewhere"
// logger.info(text) // ERROR: cannot convert value of type 'String' to expected argument type 'OSLogMessage'

// TRY IT: run `log stream --level debug --predicate 'subsystem ==
// "learn-swift-extras"'` in a second terminal, then run this lesson.
