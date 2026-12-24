// 175: Looking inside values: dump and Mirror
//
// print shows a value's description. dump shows its structure: every stored
// property, nested values indented, one per line. Both are built on Mirror,
// which lets code walk a value's parts at run time: their labels, values and
// kind. Debuggers and test tools use it. A type can choose what its mirror
// shows with CustomReflectable.
//
// Run: ./run 175

struct Address {
    var city: String
    var zip: String
}

struct Customer {
    var name: String
    var tags: [String]
    var address: Address?
}

let ada = Customer(name: "Ada", tags: ["vip"], address: Address(city: "London", zip: "N1"))

dump(ada)
// ▿ _75_dump_and_mirror.Customer      (the module name comes first)
//   - name: "Ada"
//   ▿ tags: 1 element
//     - "vip"
//   ▿ address: Optional(_75_dump_and_mirror.Address(city: "London", zip: "N1"))
//     ▿ some: _75_dump_and_mirror.Address
//       - city: "London"
//       - zip: "N1"

// Mirror lists the children: label and value.
let mirror = Mirror(reflecting: ada)
print(mirror.displayStyle!) // struct
for child in mirror.children {
    print(child.label ?? "?", "=", child.value)
}
// name = Ada
// tags = ["vip"]
// address = Optional(_75_dump_and_mirror.Address(city: "London", zip: "N1"))

// A small use: list the properties that are still empty.
func emptyFields(of value: Any) -> [String] {
    Mirror(reflecting: value).children.compactMap { child in
        if let text = child.value as? String, text.isEmpty { return child.label }
        return nil
    }
}
print(emptyFields(of: Address(city: "", zip: ""))) // ["city", "zip"]

// Tuples and enums have mirrors too.
print(Mirror(reflecting: (x: 1, y: 2)).children.map { $0.label ?? "" }) // ["x", "y"]
print(Mirror(reflecting: (1, 2)).children.map { $0.label ?? "" })       // [".0", ".1"]

// CustomReflectable replaces the mirror, here to hide a secret.
struct Login: CustomReflectable {
    var user: String
    var password: String
    var customMirror: Mirror {
        Mirror(self, children: ["user": user, "password": "***"])
    }
}
dump(Login(user: "ada", password: "hunter2"))
// ▿ _75_dump_and_mirror.Login
//   - user: "ada"
//   - password: "***"

// Mirror is for looking only: its children cannot be changed.
// Mirror(reflecting: ada).children.first!.value = "Grace" // ERROR: cannot assign to property: 'first' is a get-only property

// TRY IT: dump an array of two customers, one with no address.
