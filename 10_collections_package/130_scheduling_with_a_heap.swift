// 130: Putting it together: a scheduler built on a heap
//
// A scheduler keeps events waiting to happen and always runs the earliest
// next. A Heap ordered by time is exactly that: popMin gives the next event,
// and new events can be added at any time, even while running. Here a small
// simulation runs repeating timers and one-off reminders on a pretend clock,
// so that the output is the same every run.
//
// Run: ./run 130

import Collections

struct Event: Comparable {
    let time: Int       // in pretend seconds
    let order: Int      // breaks ties: earlier scheduled runs first
    let name: String
    let repeatEvery: Int?

    static func < (a: Event, b: Event) -> Bool {
        (a.time, a.order) < (b.time, b.order) // tuples compare left to right
    }
}

struct Scheduler {
    private var queue = Heap<Event>()
    private var nextOrder = 0
    private(set) var now = 0

    mutating func schedule(_ name: String, at time: Int, repeatEvery: Int? = nil) {
        queue.insert(Event(time: time, order: nextOrder, name: name, repeatEvery: repeatEvery))
        nextOrder += 1
    }

    // Runs events in time order until the given time. Returns what ran.
    mutating func run(until end: Int) -> [String] {
        var log: [String] = []
        while let next = queue.min, next.time <= end {
            let event = queue.removeMin()
            now = event.time
            log.append("t=\(now) \(event.name)")
            if let every = event.repeatEvery {
                schedule(event.name, at: now + every, repeatEvery: every)
            }
        }
        now = end
        return log
    }

    var pending: Int { queue.count }
}

var scheduler = Scheduler()
scheduler.schedule("autosave", at: 5, repeatEvery: 5)
scheduler.schedule("heartbeat", at: 3, repeatEvery: 3)
scheduler.schedule("meeting reminder", at: 10)
scheduler.schedule("tea", at: 7)

for line in scheduler.run(until: 12) {
    print(line)
}
// t=3 heartbeat
// t=5 autosave
// t=6 heartbeat
// t=7 tea
// t=9 heartbeat
// t=10 meeting reminder  (scheduled before this autosave was)
// t=10 autosave
// t=12 heartbeat

print("waiting:", scheduler.pending) // waiting: 2, the next heartbeat and autosave

// Events can be added between runs, and still come out in order.
scheduler.schedule("lunch", at: 14)
print(scheduler.run(until: 15)) // ["t=14 lunch", "t=15 autosave", "t=15 heartbeat"]

// Without `order`, the two events at t=10 would compare equal, and the heap
// could give them in either order. Ties need a rule of their own.

// TRY IT: add a `cancel(name:)` method. A heap cannot remove from the middle,
// so keep a Set of cancelled names and skip those events when they come up.
