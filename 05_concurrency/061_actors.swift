// 061: Actors
//
// When several tasks change the same variable at once, updates get lost: a
// data race. An actor is a reference type that guards its own state. Only
// one piece of code runs inside an actor at a time, and code outside must
// `await` to get in, waiting its turn. Swift checks this when it compiles.
//
// Run: ./run 61

actor BankAccount {
    let owner: String // a constant never changes, so it needs no guarding
    private(set) var balance = 0

    init(owner: String) {
        self.owner = owner
    }

    func deposit(_ amount: Int) {
        balance += amount // inside the actor: no await needed
    }

    func withdraw(_ amount: Int) -> Bool {
        guard balance >= amount else { return false }
        balance -= amount
        return true
    }
}

let account = BankAccount(owner: "Ada")

// A thousand deposits from a thousand child tasks, all at the same time.
await withTaskGroup(of: Void.self) { group in
    for _ in 1...1000 {
        group.addTask { await account.deposit(1) }
    }
}
print(await account.balance) // 1000: no update was lost

print(await account.withdraw(300)) // true
print(await account.withdraw(900)) // false: not enough left
print(await account.balance)       // 700
print(account.owner)               // Ada: a let can be read without await

// Code outside the actor may not change its state directly, and must await
// to read it.
// account.balance = 5 // ERROR: cannot assign to property: 'balance' setter is inaccessible
// print(account.balance) // ERROR: actor-isolated property 'balance' cannot be accessed from outside of the actor

// TRY IT: add `func transfer(_ amount: Int, to other: BankAccount) async`
// that withdraws here and deposits into the other account.
