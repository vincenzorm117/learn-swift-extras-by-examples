// 065: Global actors
//
// The main actor is one example of a global actor: a single, shared actor
// that you name with an attribute. You can make your own with `@globalActor`.
// Everything marked with it, in any type or file, shares that one actor, so
// it never runs at the same time as anything else marked with it.
//
// Run: ./run 65

@globalActor
actor StorageActor {
    static let shared = StorageActor()
}

// Everything below marked @StorageActor is guarded by that one actor.
enum Storage {
    @StorageActor static var items: [String] = []

    @StorageActor static func save(_ item: String) {
        items.append(item) // same actor: no await
    }
}

@StorageActor
final class Index {
    var count = 0
    nonisolated init() {} // making one needs no actor
    func add() { count += 1 }
}

@StorageActor
func saveAndIndex(_ item: String, in index: Index) {
    Storage.save(item) // also on StorageActor, so a plain call
    index.add()
}

// A class on a global actor is Sendable: the actor guards it.
let index = Index()

await withTaskGroup(of: Void.self) { group in
    for n in 1...50 {
        group.addTask { await saveAndIndex("item \(n)", in: index) }
    }
}
print(await Storage.items.count) // 50
print(await index.count)         // 50

// One hop and several steps, all on the storage actor:
let firstTwo = await Task { @StorageActor in
    Storage.items.sorted().prefix(2).joined(separator: ", ")
}.value
print(firstTwo) // item 1, item 10

// The main actor is a different actor, so it must await, and even then it
// may not change the storage from outside.
// Storage.items.append("x") // ERROR: global actor 'StorageActor'-isolated static property 'items' can not be mutated from the main actor

// Only types and their members, and global functions, can be marked. A
// variable in top-level code belongs to the main actor already.
// @StorageActor var loose = 0 // ERROR: top-level code variables cannot have a global actor

// TRY IT: add a @StorageActor function that removes every saved item, and
// call it before printing the counts.
