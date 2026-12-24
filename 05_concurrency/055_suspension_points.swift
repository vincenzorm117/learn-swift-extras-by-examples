// 055: Suspension points
//
// Each `await` is a possible suspension point: the function may pause there
// and carry on later. Between two awaits, code runs straight through. Awaits
// in a row run one after another, not side by side, so their waits add up.
// One `await` can cover a whole expression with several async calls in it.
//
// Run: ./run 55

func step(_ name: String, ms: Int) async -> Int {
    print("start \(name)")
    try? await Task.sleep(for: .milliseconds(ms)) // a suspension point
    print("end \(name)")
    return ms
}

let clock = ContinuousClock()
let start = clock.now

let a = await step("a", ms: 20)
let b = await step("b", ms: 20)
let c = await step("c", ms: 20)
// start a, end a, start b, end b, start c, end c: strictly in order.

let elapsed = clock.now - start
print(a + b + c)                         // 60
print(elapsed >= .milliseconds(60))      // true: the three waits added up

// One await covers both calls in this expression. They still run one at a
// time, left to right.
let total = await step("d", ms: 5) + step("e", ms: 5)
print(total) // 10

// An await does not have to suspend. If the value is ready, the function
// carries straight on; `await` only says that it might pause.
func ready() async -> Int { 42 }
print(await ready()) // 42

// Only an async function can contain a suspension point. A closure that
// awaits is async too, so it cannot be passed where a plain closure is
// expected, such as to `map` on an array.
// let doubled = [1, 2].map { await step("f", ms: $0) } // ERROR: cannot pass function of type '(Int) async -> Int' to parameter expecting synchronous function type

// TRY IT: change the sleeps to 10, 20 and 30 ms. What is the least the
// elapsed time can be now?
