// 157: NotificationCenter
//
// NotificationCenter broadcasts named messages inside one program: whoever
// posts does not know who listens. There are four ways to listen: a closure,
// a Combine publisher, an async sequence of notifications, and (new in macOS
// 26) typed messages, which carry real Swift values instead of a userInfo
// dictionary, and say whether they arrive on the main actor or asynchronously.
//
// Run: ./run 157

import Combine
import Foundation

let center = NotificationCenter.default
let scoreChanged = Notification.Name("ScoreChanged")

// 1. A closure. queue: nil runs it on the posting thread, at once.
let token = center.addObserver(forName: scoreChanged, object: nil, queue: nil) { note in
    print("closure got", note.userInfo?["score"] ?? "nothing")
}
center.post(name: scoreChanged, object: nil, userInfo: ["score": 10]) // closure got 10
center.removeObserver(token) // stop listening
center.post(name: scoreChanged, object: nil) // nobody prints

// 2. A Combine publisher of Notification values.
let subscription = center.publisher(for: scoreChanged)
    .compactMap { $0.userInfo?["score"] as? Int }
    .sink { print("publisher got", $0) }
center.post(name: scoreChanged, object: nil, userInfo: ["score": 20]) // publisher got 20
subscription.cancel()

// 3. An async sequence. A task reads it while we post.
let listener = Task {
    for await note in center.notifications(named: scoreChanged) {
        print("sequence got", note.name.rawValue) // sequence got ScoreChanged
        break
    }
}
try await Task.sleep(for: .milliseconds(50)) // give the task time to start listening
center.post(name: scoreChanged, object: nil)
await listener.value

// 4. Typed messages. An AsyncMessage is Sendable and is delivered to async
// observers; its name defaults to the type's name. Subject is the type of
// object that may send it.
final class Game: Sendable {}

struct ScoreMessage: NotificationCenter.AsyncMessage {
    typealias Subject = Game
    let player: String
    let score: Int
}

let game = Game()
let messages = Task {
    for await message in center.messages(of: game, for: ScoreMessage.self) {
        print("message: \(message.player) has \(message.score)") // message: Ada has 30
        break
    }
}
try await Task.sleep(for: .milliseconds(50))
center.post(ScoreMessage(player: "Ada", score: 30), subject: game)
await messages.value

// An AsyncMessage may be delivered on another thread, so it must be Sendable,
// and the compiler checks what it holds.
// struct NoteMessage: NotificationCenter.AsyncMessage { typealias Subject = Game; let text: NSMutableString } // ERROR: stored property 'text' of 'Sendable'-conforming struct 'NoteMessage' has non-Sendable type 'NSMutableString'

// TRY IT: add a MainActorMessage and observe it with center.addObserver(of:
// game, for: YourMessage.self) { message in ... }.
