// 182: Accessor macros: get and set written for you
//
// An accessor macro is attached to a property and gives it accessors: get,
// set, willSet and so on. It turns a stored property into a computed one
// whose value lives somewhere else. Here each @Setting property reads and
// writes the struct's `storage` dictionary, the way settings are kept in a
// file or UserDefaults. See SettingMacros/SettingMacro.swift.
//
// Run: ./run 182

import Setting

struct Preferences {
    var storage: [String: String] = [:]

    @Setting var theme: String?
    @Setting("user_name") var userName: String?
}

// The macro turned `theme` into:
//     var theme: String? {
//         get { storage["theme"] }
//         set { storage["theme"] = newValue }
//     }

var preferences = Preferences()
preferences.theme = "dark"
preferences.userName = "ada"
print(preferences.theme ?? "none")                // dark
print(preferences.storage.sorted { $0.key < $1.key }) // [(key: "theme", value: "dark"), (key: "user_name", value: "ada")]

// Writing to storage directly is seen through the property.
preferences.storage["theme"] = "light"
print(preferences.theme ?? "none") // light
preferences.theme = nil            // removes the key
print(preferences.storage.count)   // 1

// The macro checks how it is used.
// struct A { var storage: [String: String] = [:]; @Setting let fixed: String? } // ERROR: @Setting needs a 'var' property
// struct B { var storage: [String: String] = [:]; @Setting var font: String? = "Menlo" } // ERROR: @Setting properties cannot have a starting value

// The expansion uses `storage`, so the type must have one.
// struct C { @Setting var size: String? } // ERROR: cannot find 'storage' in scope

// TRY IT: make the generated `set` accessor print the key and `newValue`
// before it stores them. (A `willSet` would not work here: Swift does not
// allow willSet next to a getter and setter.)
