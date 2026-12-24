// 169: Levels and metadata
//
// There are seven levels, from trace (the most detail) to critical. A logger
// writes lines at its logLevel and above. Metadata is a set of key-value
// pairs attached to lines: set it on the logger to add it to every line, or
// pass it with one call. Keep values short and structured, so that tools can
// search them; keep the message itself a fixed sentence.
//
// Run: ./run 169

import Logging

// Log to standard output, so the lines come in order with print. The set-up
// is explained in the next lesson.
LoggingSystem.bootstrap(StreamLogHandler.standardOutput)

var logger = Logger(label: "orders")
print(Logger.Level.allCases.map(\.rawValue))
// ["trace", "debug", "info", "notice", "warning", "error", "critical"]

logger.logLevel = .warning
logger.info("hidden")          // below warning
logger.error("payment failed") // ... error orders: [_69_levels_and_metadata] payment failed

// Levels compare, so you can test them.
print(Logger.Level.error > .warning) // true

// Metadata for one line. Values can be strings, lists or nested dictionaries.
logger.logLevel = .info
logger.info("order placed", metadata: ["order": "1042", "items": ["tea", "cups"]])
// ... info orders: items=["tea", "cups"] order=1042 [_69_levels_and_metadata] order placed

// Metadata on the logger appears on every line from it.
logger[metadataKey: "request"] = "r-77"
logger.info("checking stock")
// ... info orders: request=r-77 [_69_levels_and_metadata] checking stock

// Non-string values are written with "\(...)" interpolation.
let total = 12.5
logger.notice("charged", metadata: ["amount": "\(total)"])
// ... notice orders: amount=12.5 request=r-77 [_69_levels_and_metadata] charged

// An error can be passed along with an error-level line.
struct CardDeclined: Error {}
logger.error("payment failed", error: CardDeclined())
// ... error orders: error.message=CardDeclined() error.type=_69_levels_and_metadata.CardDeclined
//     request=r-77 [_69_levels_and_metadata] payment failed (on one line)

// Metadata values must be Logger.MetadataValue, not any value.
// logger.info("charged", metadata: ["amount": total]) // ERROR: cannot convert value of type 'Double' to expected dictionary value type 'Logger.MetadataValue'

// TRY IT: make a second logger with label "billing" and level .trace, and
// log one line at each of the seven levels.
