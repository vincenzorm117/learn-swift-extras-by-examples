// 086: An event pipeline: putting it together
//
// A small monitoring tool. Readings come from two sensors, each an
// AsyncStream; commands come through an AsyncChannel. One merged loop handles
// them all. Faulty readings are filtered out, the rest are batched by count,
// and each batch is summarised. A "stop" command ends the pipeline, and
// cancelling its task shuts the sources down.
//
// Run: ./run 86

import AsyncAlgorithms

enum Event: Sendable {
    case reading(sensor: String, value: Int)
    case command(String)
}

// A sensor that gives its values a few milliseconds apart.
func sensor(_ name: String, values: [Int], everyMs: Int) -> AsyncStream<Event> {
    AsyncStream { continuation in
        let producer = Task {
            for value in values {
                try? await Task.sleep(for: .milliseconds(everyMs))
                continuation.yield(.reading(sensor: name, value: value))
            }
            continuation.finish()
        }
        continuation.onTermination = { _ in producer.cancel() }
    }
}

// Commands arrive through a channel: whoever sends waits until the pipeline
// takes the command.
let commands = AsyncChannel<Event>()

// Keeps the results; the pipeline and the reporting code share it.
actor Summary {
    private(set) var batches: [String] = []
    private(set) var commandsSeen: [String] = []

    func add(batch: [Int]) {
        let average = batch.reduce(0, +) / batch.count
        batches.append("\(batch.count) readings, average \(average)")
    }

    func add(command: String) { commandsSeen.append(command) }
}

let summary = Summary()

let pipeline = Task {
    let readings = merge(
        sensor("kitchen", values: [20, 21, 999, 22, 23, 21], everyMs: 3),
        sensor("garage", values: [12, 11, -50, 13, 12, 14], everyMs: 4)
    )
    let events = merge(readings, commands)

    var pending: [Int] = []
    loop: for await event in events {
        switch event {
        case .reading(_, let value) where value < -40 || value > 60:
            continue // faulty: drop it
        case .reading(_, let value):
            pending.append(value)
            if pending.count == 5 { // a batch is full
                await summary.add(batch: pending)
                pending.removeAll()
            }
        case .command("stop"):
            await summary.add(command: "stop")
            break loop // leaving the loop cancels the merged sources
        case .command(let other):
            await summary.add(command: other)
        }
    }
    if !pending.isEmpty { await summary.add(batch: pending) } // the remainder
}

// Send commands while the sensors run. Each send waits for the pipeline.
await commands.send(.command("status"))
try? await Task.sleep(for: .milliseconds(60)) // let all the readings arrive
await commands.send(.command("stop"))
await pipeline.value

for line in await summary.batches {
    print(line)
}
// 5 readings, average ...
// 5 readings, average ...
// The two sensors interleave, so which readings share a batch can vary,
// but there are always 10 good readings in all.
print(await summary.commandsSeen) // ["status", "stop"]

// TRY IT: debounce the commands so that a burst of "status" commands only
// counts once.
