// 062: Actor reentrancy
//
// An actor runs one piece of code at a time, but at each `await` inside an
// actor method, the actor lets other callers in. So the state you checked
// before an await may have changed after it. This is called reentrancy. The
// fix is to change the state before awaiting, or to check it again after.
//
// Run: ./run 62

// A cache that downloads a picture the first time it is asked for.
actor NaiveCache {
    var pictures: [String: String] = [:]
    var downloads = 0

    func picture(named name: String) async -> String {
        if let cached = pictures[name] { return cached }
        // Suspends here, and a second caller can come in and also find
        // nothing in the cache.
        try? await Task.sleep(for: .milliseconds(10))
        downloads += 1
        let picture = "<\(name)>"
        pictures[name] = picture
        return picture
    }
}

let naive = NaiveCache()
async let a = naive.picture(named: "cat")
async let b = naive.picture(named: "cat")
print(await a, await b)        // <cat> <cat>
print(await naive.downloads)   // 2: the same picture was downloaded twice

// The fix: remember the work in progress before the first await, as a Task.
// The second caller finds that task and waits for it instead.
actor Cache {
    var pictures: [String: Task<String, Never>] = [:]
    var downloads = 0

    func picture(named name: String) async -> String {
        if let existing = pictures[name] {
            return await existing.value
        }
        let download = Task {
            try? await Task.sleep(for: .milliseconds(10))
            downloads += 1 // this task runs on the actor too, as it was made here
            return "<\(name)>"
        }
        pictures[name] = download // stored before any await
        return await download.value
    }
}

let cache = Cache()
async let c = cache.picture(named: "cat")
async let d = cache.picture(named: "cat")
print(await c, await d)       // <cat> <cat>
print(await cache.downloads)  // 1

// TRY IT: give NaiveCache a second check of `pictures` after the sleep. Does
// that stop the double download, or only the double store?
