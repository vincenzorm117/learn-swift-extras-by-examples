// 107: Setup and teardown: init and deinit
//
// A suite's init runs before each of its tests, because every test gets a
// fresh instance. That is the place for setup. For teardown, make the suite a
// class (or an actor) and put the cleanup in deinit, which runs when the test
// is over. Here each test gets an empty folder of its own, removed afterwards.
//
// Run: ./run 107

import Foundation
import Testing

// The code under test: a tiny store of notes, one file per note.
struct NoteStore {
    let folder: URL

    func save(_ text: String, as name: String) throws {
        try text.write(to: folder.appending(path: name + ".txt"), atomically: true, encoding: .utf8)
    }

    func load(_ name: String) throws -> String {
        try String(contentsOf: folder.appending(path: name + ".txt"), encoding: .utf8)
    }

    func names() throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path)
            .map { String($0.dropLast(4)) } // drop ".txt"
            .sorted()
    }
}

@Suite final class NoteStoreTests {
    let folder: URL
    let store: NoteStore

    // Setup: runs again for every test, so tests never share a folder.
    init() throws {
        folder = FileManager.default.temporaryDirectory
            .appending(path: "lesson107-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        store = NoteStore(folder: folder)
    }

    // Teardown: runs when the test has finished, passed or failed.
    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    @Test func startsEmpty() throws {
        #expect(try store.names().isEmpty)
    }

    @Test func savesAndLoads() throws {
        try store.save("buy milk", as: "shopping")
        #expect(try store.load("shopping") == "buy milk")
    }

    @Test func listsNamesInOrder() throws {
        try store.save("b", as: "beta")
        try store.save("a", as: "alpha")
        #expect(try store.names() == ["alpha", "beta"])
    }
}

// The tests run in parallel, each in its own folder, so startsEmpty passes
// even while the others are writing files.

// A copyable struct has no deinit, so cleanup needs a class or an actor.
// (Swift Testing also has test-scoping traits for shared setup and cleanup.)
// struct Fixture { deinit {} } // ERROR: deinitializer cannot be declared in struct 'Fixture' that conforms to 'Copyable'

// TRY IT: print the folder path in init and in deinit, and run the tests. Is
// every folder gone afterwards?
