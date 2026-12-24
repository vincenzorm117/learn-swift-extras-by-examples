// 148: Every new value: Observations
//
// `Observations` (Swift 6.2, macOS 26) turns observation into an async
// sequence. Give it a closure that reads tracked properties; it yields the
// closure's result now, and again after each change. Changes made together,
// with no suspension point between them, arrive as one value: you see the
// state after the change, not each step on the way.
//
// Run: ./run 148

import Observation

// The class is on the main actor, so the main actor protects its state and
// it can be shared with the sequence's closure safely.
@MainActor
@Observable
final class Download {
    var percent = 0
    var file = "photo.jpg"
}

let download = Download()

// A task that makes changes, pausing between them as real work would.
let worker = Task {
    for percent in [25, 50, 75] {
        try await Task.sleep(for: .milliseconds(50))
        download.percent = percent
    }
    try await Task.sleep(for: .milliseconds(50))
    download.file = "done.jpg" // two changes with no await between them
    download.percent = 100
}

let progress = Observations { "\(download.file) \(download.percent)%" }

for await line in progress {
    print(line)
    if download.percent == 100 { break } // the sequence never ends by itself
}
// photo.jpg 0%
// photo.jpg 25%
// photo.jpg 50%
// photo.jpg 75%
// done.jpg 100% (the two last changes came as one value)

try await worker.value

// TRY IT: change `file` in the loop above as well. Is a value printed for it?
