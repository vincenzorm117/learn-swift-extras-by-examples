// 154: Schedulers and timing
//
// A scheduler says where and when Combine does its work. DispatchQueue and
// RunLoop are both schedulers. receive(on:) moves the values onto one; delay,
// debounce and Timer.publish use one to wait. RunLoop.main only runs while
// something runs the main run loop: an app does that for you, but a
// command-line program must call RunLoop.main.run(until:) itself, as here.
// The timings are wide apart, so the output is always the same.
//
// Run: ./run 154

import Combine
import Foundation

var subscriptions = Set<AnyCancellable>()

// Timer.publish sends the current Date at each tick. autoconnect starts it
// when someone subscribes; prefix(3) stops it after three ticks.
Timer.publish(every: 0.25, on: .main, in: .common)
    .autoconnect()
    .prefix(3)
    .scan(0) { count, _ in count + 1 }
    .sink { print("tick", $0) }
    .store(in: &subscriptions)

// debounce waits for a pause: only a value followed by 0.1 seconds of quiet
// gets through. Typing in a search field is the classic use.
let typed = PassthroughSubject<String, Never>()
typed
    .debounce(for: .seconds(0.1), scheduler: RunLoop.main)
    .sink { print("search for:", $0) }
    .store(in: &subscriptions)

// delay holds every value back for a while, on the given scheduler.
Just("late hello")
    .delay(for: .seconds(0.4), scheduler: DispatchQueue.main)
    .sink { print($0) }
    .store(in: &subscriptions)

// Send some "keystrokes" at chosen moments, in seconds from now.
for (time, text) in [(0.0, "s"), (0.03, "sw"), (0.06, "swi"), (0.55, "swift")] {
    DispatchQueue.main.asyncAfter(deadline: .now() + time) { typed.send(text) }
}

print("waiting")
RunLoop.main.run(until: Date(timeIntervalSinceNow: 1)) // let the timers fire
// waiting
// search for: swi  (s and sw were followed too soon by another keystroke)
// tick 1
// late hello
// tick 2
// search for: swift
// tick 3
print("done") // done

// TRY IT: change the debounce to throttle(for: .seconds(0.1), scheduler:
// RunLoop.main, latest: true). Which searches are printed now?
