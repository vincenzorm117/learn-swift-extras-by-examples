// 168: swift-log: a Logger
//
// swift-log is Apple's logging API for Swift packages, on every platform. A
// library logs to a Logger and does not decide where the lines go; the program
// decides, once, at start-up (lesson 170). With no set-up, lines go to
// standard error with a timestamp, the level, the logger's label and the
// module. Messages below `info` are left out by default.
//
// Run: ./run 168

import Logging

// The label names the part of the program that logs, usually reverse-DNS.
let logger = Logger(label: "com.example.shop")

logger.info("shop opened")
// 2026-12-24T09:00:00-0700 info com.example.shop: [_68_swift_log] shop opened
// (with the time now in place of the one shown; a module name cannot start
// with a digit, so the module 168_swift_log is called _68_swift_log)

logger.warning("stock is low")
// ... warning com.example.shop: [_68_swift_log] stock is low

logger.debug("not shown") // below info, so it is dropped without a sound

// The message is built only if the line will be written. This interpolation
// is never evaluated, because debug is off.
func expensiveSummary() -> String {
    print("summary built") // never printed
    return "lots of detail"
}
logger.debug("state: \(expensiveSummary())")

// A Logger is a value. Copies can be changed on their own.
var chatty = logger
chatty.logLevel = .debug
chatty.debug("now shown")
// ... debug com.example.shop: [_68_swift_log] now shown
logger.debug("still not shown") // the original is unchanged

print("done") // done (standard output, so it may appear before the log lines)

// A logger message is not just any String expression.
let text = "built elsewhere"
// logger.info(text) // ERROR: cannot convert value of type 'String' to expected argument type 'Logger.Message'
logger.info("\(text)") // interpolation is the way in

// TRY IT: run `./run 168 2>/dev/null`. What is left, and why?
