// 073: Parallel work: putting it together
//
// A small batch job: "resize" a list of pictures, at most three at a time,
// with progress reported to an actor, a timeout on each picture, and
// cancellation of the whole batch if one fails badly. Results are sorted at
// the end, because tasks finish in no fixed order.
//
// Run: ./run 73

struct Picture: Sendable {
    let name: String
    let size: Int // pretend kilobytes; bigger takes longer
}

struct Resized: Sendable {
    let name: String
    let newSize: Int
}

enum ResizeError: Error {
    case corrupt(String)
    case tooSlow(String)
}

// Collects progress from many tasks at once.
actor Progress {
    private(set) var done = 0
    private(set) var failures: [String] = []
    let total: Int

    init(total: Int) { self.total = total }

    func finished() { done += 1 }
    func failed(_ name: String) { failures.append(name) }
}

// @concurrent: this is the heavy work, so keep it off the main actor.
@concurrent
func resize(_ picture: Picture) async throws -> Resized {
    if picture.size == 0 { throw ResizeError.corrupt(picture.name) }
    try await Task.sleep(for: .milliseconds(picture.size / 10))
    return Resized(name: picture.name, newSize: picture.size / 4)
}

// Gives up on one picture after `limit`, as in lesson 060.
func resize(_ picture: Picture, limit: Duration) async throws -> Resized {
    try await withThrowingTaskGroup(of: Resized.self) { group in
        group.addTask { try await resize(picture) }
        group.addTask {
            try await Task.sleep(for: limit)
            throw ResizeError.tooSlow(picture.name)
        }
        let first = try await group.next()!
        group.cancelAll()
        return first
    }
}

// Resizes all the pictures, keeping at most `width` running at once. A slow
// picture is skipped; a corrupt one stops the whole batch.
func resizeAll(_ pictures: [Picture], width: Int, progress: Progress) async throws -> [Resized] {
    try await withThrowingTaskGroup(of: Resized?.self) { group in
        var pending = pictures[...]
        var results: [Resized] = []

        func startNext() {
            guard let picture = pending.popFirst() else { return }
            group.addTask {
                do {
                    let resized = try await resize(picture, limit: .milliseconds(40))
                    await progress.finished()
                    return resized
                } catch ResizeError.tooSlow(let name) {
                    await progress.failed(name)
                    return nil // skip it, keep going
                }
            }
        }

        for _ in 0..<width { startNext() }   // fill the first slots
        while let result = try await group.next() {
            if let result { results.append(result) }
            startNext()                       // one finished, so start another
        }
        return results.sorted { $0.name < $1.name }
    }
}

let pictures = [
    Picture(name: "beach", size: 200),
    Picture(name: "cat", size: 120),
    Picture(name: "dog", size: 80),
    Picture(name: "huge", size: 2000), // takes 200 ms: over the limit
    Picture(name: "map", size: 160),
]

let progress = Progress(total: pictures.count)
let resized = try await resizeAll(pictures, width: 3, progress: progress)
for picture in resized {
    print(picture.name, picture.newSize)
}
// beach 50, cat 30, dog 20, map 40
print("done \(await progress.done) of \(progress.total)") // done 4 of 5
print("skipped \(await progress.failures)")              // skipped ["huge"]

// A corrupt picture throws out of the group, which cancels the rest.
do {
    let broken = pictures + [Picture(name: "glitch", size: 0)]
    _ = try await resizeAll(broken, width: 3, progress: Progress(total: broken.count))
} catch {
    print("batch stopped: \(error)") // batch stopped: corrupt("glitch")
}

// TRY IT: report progress as a percentage each time a picture finishes.
