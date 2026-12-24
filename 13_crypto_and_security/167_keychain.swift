// 167: The Keychain
//
// The Keychain is the system's store for passwords, tokens and keys,
// encrypted and kept apart from other apps. Its API is a set of C functions
// that take dictionaries: SecItemAdd stores an item, SecItemCopyMatching finds
// one, SecItemUpdate changes it and SecItemDelete removes it. Each returns an
// OSStatus code. This lesson really writes to your login keychain, under a
// name of its own, and always deletes the item again before it ends.
//
// Run: ./run 167

import Foundation
import Security

struct KeychainError: Error, CustomStringConvertible {
    let status: OSStatus
    var description: String {
        let text = SecCopyErrorMessageString(status, nil) as String? ?? "unknown"
        return "\(status): \(text)"
    }
}

func check(_ status: OSStatus) throws(KeychainError) {
    guard status == errSecSuccess else { throw KeychainError(status: status) }
}

// The query that names our item: a generic password, by service and account.
func itemQuery() -> [String: Any] {
    [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "learn-swift-extras.lesson167", // unique, so we touch nothing else
        kSecAttrAccount as String: "demo-user",
    ]
}

func readPassword() throws(KeychainError) -> String {
    var query = itemQuery()
    query[kSecReturnData as String] = true // give back the secret itself
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var result: CFTypeRef?
    try check(SecItemCopyMatching(query as CFDictionary, &result))
    // With kSecReturnData, a match always comes back as Data.
    return String(decoding: result as! Data, as: UTF8.self)
}

// Remove anything left from an earlier run that was stopped halfway.
SecItemDelete(itemQuery() as CFDictionary)

do {
    // From here on, the item is removed however this block is left.
    defer {
        let status = SecItemDelete(itemQuery() as CFDictionary)
        print("deleted:", status == errSecSuccess) // deleted: true
    }

    var newItem = itemQuery()
    newItem[kSecValueData as String] = Data("s3cret".utf8)
    try check(SecItemAdd(newItem as CFDictionary, nil))
    print("added")                    // added
    print("read:", try readPassword()) // read: s3cret

    // Adding it a second time fails: the item is already there.
    do {
        try check(SecItemAdd(newItem as CFDictionary, nil))
    } catch {
        print(error) // -25299: The specified item already exists in the keychain.
    }

    // Change the secret in place.
    let changes: [String: Any] = [kSecValueData as String: Data("n3w-s3cret".utf8)]
    try check(SecItemUpdate(itemQuery() as CFDictionary, changes as CFDictionary))
    print("read:", try readPassword()) // read: n3w-s3cret
} catch {
    print("keychain error:", error)
}

// Once deleted, the item cannot be found.
do {
    _ = try readPassword()
} catch {
    print(error) // -25300: The specified item could not be found in the keychain.
}

// TRY IT: store a second item under another account name, read both back,
// and make sure both are deleted at the end.
