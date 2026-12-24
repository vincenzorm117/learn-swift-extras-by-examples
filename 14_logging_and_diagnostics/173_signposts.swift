// 173: Signposts: marking intervals for tools
//
// A signpost marks a moment or an interval in the system log, so that a tool
// can show where the time went. OSSignposter begins and ends intervals and
// emits single events. Instruments draws them on a timeline; with only the
// Command Line Tools, watch them as text with
//     log stream --signpost --predicate 'subsystem == "learn-swift-extras"'
// They cost almost nothing when nobody is watching.
//
// Run: ./run 173

import Foundation
import OSLog

let signposter = OSSignposter(subsystem: "learn-swift-extras", category: .pointsOfInterest)

func work(milliseconds: Int) {
    Thread.sleep(forTimeInterval: Double(milliseconds) / 1000)
}

// An interval: begin returns a state, which end needs.
let id = signposter.makeSignpostID()
let state = signposter.beginInterval("load", id: id, "file \(1)")
work(milliseconds: 30)
signposter.emitEvent("halfway", id: id) // a single moment inside it
work(milliseconds: 30)
signposter.endInterval("load", state)

// withIntervalSignpost wraps a closure, and returns its result.
let total = signposter.withIntervalSignpost("sum") {
    (1...1_000).reduce(0, +)
}
print(total) // 500500

// Intervals that overlap need their own IDs, so tools can pair them up.
let first = signposter.beginInterval("download", id: signposter.makeSignpostID())
let second = signposter.beginInterval("download", id: signposter.makeSignpostID())
signposter.endInterval("download", first)
signposter.endInterval("download", second)

print(signposter.isEnabled) // true when the system is recording signposts
// With `log stream --signpost` running, the other terminal shows lines like:
// ... [learn-swift-extras:PointsOfInterest] [spid 0x..., process, begin] load
// ... [learn-swift-extras:PointsOfInterest] [spid 0x..., process, event] halfway
// ... [learn-swift-extras:PointsOfInterest] [spid 0x..., process,   end] load

// The name must be a literal: it is stored once, not built each time.
let name: StaticString = "load"
let label = "lo" + "ad"
// signposter.emitEvent(label) // ERROR: cannot convert value of type 'String' to expected argument type 'StaticString'
signposter.emitEvent(name)

// TRY IT: wrap each step of a small loop in its own interval, and watch them
// with log stream.
