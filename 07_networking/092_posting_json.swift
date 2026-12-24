// 092: POST JSON
//
// To send data, encode it as the request body and say what it is with a
// Content-Type header. The method is usually POST to create something and
// PUT to replace it. A server often answers 201 Created, with the new item,
// now carrying the ID the server gave it.
//
// Run: ./run 92

import Foundation
import NetSupport
import Synchronization

struct NewTodo: Codable, Sendable {
    let title: String
}

struct Todo: Codable, Sendable {
    let id: Int
    let title: String
    let done: Bool
}

// The server keeps its todos in a Mutex, as handlers can run at the same
// time (lesson 069).
let todos = Mutex<[Todo]>([])

let server = TestServer()
server.post("/todos") { request in
    guard request.header("Content-Type") == "application/json",
          let new = try? request.decode(NewTodo.self),
          !new.title.isEmpty else {
        return .text("expected a JSON todo with a title", status: 400)
    }
    let todo = todos.withLock { list in
        let todo = Todo(id: list.count + 1, title: new.title, done: false)
        list.append(todo)
        return todo
    }
    return .json(todo, status: 201)
}
server.get("/todos") { _ in .json(todos.withLock { $0 }) }
try await server.start()
defer { server.stop() }

let session = URLSession(configuration: .ephemeral)

func create(_ title: String) async throws -> (status: Int, todo: Todo?) {
    var request = URLRequest(url: server.url("/todos"))
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONEncoder().encode(NewTodo(title: title))

    let (data, response) = try await session.data(for: request)
    let status = (response as? HTTPURLResponse)?.statusCode ?? 0
    return (status, try? JSONDecoder().decode(Todo.self, from: data))
}

let milk = try await create("Buy milk")
print(milk.status, milk.todo?.id ?? 0, milk.todo?.title ?? "") // 201 1 Buy milk

let walk = try await create("Walk the dog")
print(walk.status, walk.todo?.id ?? 0) // 201 2

let empty = try await create("")
print(empty.status, empty.todo == nil) // 400 true: the server refused it

let (data, _) = try await session.data(from: server.url("/todos"))
print(String(decoding: data, as: UTF8.self))
// [{"done":false,"id":1,"title":"Buy milk"},{"done":false,"id":2,"title":"Walk the dog"}]

// `upload(for:from:)` sends the body as a separate argument instead of
// setting httpBody. It suits larger bodies, and gives the same answer.
var upload = URLRequest(url: server.url("/todos"))
upload.httpMethod = "POST"
upload.setValue("application/json", forHTTPHeaderField: "Content-Type")
let (uploaded, _) = try await session.upload(for: upload, from: Data(#"{"title":"Read"}"#.utf8))
print(String(decoding: uploaded, as: UTF8.self)) // {"done":false,"id":3,"title":"Read"}

// TRY IT: add a PUT route "/todos/done" that marks the todo whose id is in the
// body as done.
