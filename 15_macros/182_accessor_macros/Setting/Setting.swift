// The library half of lesson 182. An accessor macro adds `get`, `set` and
// friends to a property. The key is optional: by default it is the
// property's own name.

/// Stores the property in the type's `storage` dictionary, under `key`.
@attached(accessor)
public macro Setting(_ key: String? = nil) =
    #externalMacro(module: "SettingMacros", type: "SettingMacro")
