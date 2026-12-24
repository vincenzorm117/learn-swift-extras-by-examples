// 170: A LogHandler of your own, and bootstrapping
//
// A Logger passes each line to its LogHandler, which decides what to do with
// it: print it, send it to a file or a server, or keep it for a test.
// LoggingSystem.bootstrap tells swift-log which handler to make for each new
// logger. Call it once, at the very start of the program; libraries never call
// it. This handler prints short lines with no timestamp.
//
// Run: ./run 170

import Logging

struct ShortLogHandler: LogHandler {
    let label: String
    var logLevel: Logger.Level = .info
    var metadata: Logger.Metadata = [:]

    // Metadata is part of the handler's value, through this subscript.
    subscript(metadataKey key: String) -> Logger.Metadata.Value? {
        get { metadata[key] }
        set { metadata[key] = newValue }
    }

    // Called only for lines at logLevel or above: Logger has checked already.
    func log(event: LogEvent) {
        let all = metadata.merging(event.metadata ?? [:]) { _, new in new }
        let extras = all.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
        let tail = extras.isEmpty ? "" : " {" + extras.joined(separator: ", ") + "}"
        print("[\(event.level.rawValue.uppercased())] \(label): \(event.message)\(tail)")
    }
}

// From now on, every Logger(label:) gets a ShortLogHandler.
LoggingSystem.bootstrap { label in
    ShortLogHandler(label: label)
}

var logger = Logger(label: "app")
logger.info("started")                         // [INFO] app: started
logger.debug("hidden")                         // below info
logger[metadataKey: "user"] = "ada"
logger.warning("disk", metadata: ["free": "2GB"]) // [WARNING] app: disk {free=2GB, user=ada}

let other = Logger(label: "net")
other.error("timeout")                         // [ERROR] net: timeout

// One logger can feed several handlers at once.
let both = Logger(label: "both") { label in
    MultiplexLogHandler([ShortLogHandler(label: label + "-1"), ShortLogHandler(label: label + "-2")])
}
both.notice("twice")
// [NOTICE] both-1: twice
// [NOTICE] both-2: twice

// A handler must be Sendable: loggers are used from many tasks at once. A
// struct of Sendable values, like this one, is Sendable by itself.

// TRY IT: write a handler that keeps every message in an array instead of
// printing it. What does it need, to be Sendable? (Mutex, lesson 069)
