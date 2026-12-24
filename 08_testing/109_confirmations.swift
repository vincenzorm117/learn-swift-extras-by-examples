// 109: Confirmations: checking that something happened
//
// Some code reports back through a callback instead of a return value: an
// event handler, a delegate, a notification. To test it, wrap the code in
// `confirmation`, and call `confirm()` from the callback. The test fails if
// confirm was called a different number of times than expected. An expected
// count of 0 checks that something never happens.
//
// Run: ./run 109

import Testing

// The code under test calls its handlers when the value crosses a limit.
final class Thermostat {
    var limit: Double
    var onTooHot: (Double) -> Void = { _ in }
    var onBackToNormal: () -> Void = {}
    private var tooHot = false

    init(limit: Double) {
        self.limit = limit
    }

    func record(_ temperature: Double) {
        if temperature > limit, !tooHot {
            tooHot = true
            onTooHot(temperature)
        } else if temperature <= limit, tooHot {
            tooHot = false
            onBackToNormal()
        }
    }
}

@Test func warnsOnceWhenItGetsTooHot() async {
    let thermostat = Thermostat(limit: 25)
    await confirmation("too hot") { tooHot in
        thermostat.onTooHot = { _ in tooHot() }
        // Three readings above the limit, but only one crossing.
        for reading in [20.0, 26, 27, 28] {
            thermostat.record(reading)
        }
    }
}

@Test func countsEveryCrossing() async {
    let thermostat = Thermostat(limit: 25)
    await confirmation("too hot", expectedCount: 2) { tooHot in
        thermostat.onTooHot = { _ in tooHot() }
        for reading in [26.0, 24, 30, 20] {
            thermostat.record(reading)
        }
    }
}

@Test func coolWeatherNeverWarns() async {
    let thermostat = Thermostat(limit: 25)
    await confirmation("too hot", expectedCount: 0) { tooHot in
        thermostat.onTooHot = { _ in tooHot() }
        thermostat.onBackToNormal = { Issue.record("was never too hot") }
        for reading in [10.0, 15, 20] {
            thermostat.record(reading)
        }
    }
}

// confirm() must be called before the confirmation's closure returns. Code
// that calls back later, from another task, has to be awaited inside it.

// TRY IT: change countsEveryCrossing to expect 3 crossings and read the
// failure message. Then try expectedCount: 1...3, a range.
