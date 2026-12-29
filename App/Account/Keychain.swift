import Foundation
import Security

/// One short text in the Keychain. It is readable only while the iPhone is unlocked, and never moves to another device.
nonisolated struct KeychainText {
    let name: String

    private var query: [CFString: Any] {
        [kSecClass: kSecClassGenericPassword, kSecAttrService: "com.gokulkrishh.kaasu", kSecAttrAccount: name]
    }

    func read() -> String? {
        var found: CFTypeRef?
        let search = query.merging([kSecReturnData: true]) { $1 }
        guard SecItemCopyMatching(search as CFDictionary, &found) == errSecSuccess, let data = found as? Data else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }

    func save(_ text: String) {
        remove()
        let item = query.merging([
            kSecValueData: Data(text.utf8), kSecAttrAccessible: kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
        ]) { $1 }
        // If this fails the owner is asked to sign in again next time, and nothing else is lost.
        SecItemAdd(item as CFDictionary, nil)
    }

    func remove() { SecItemDelete(query as CFDictionary) }
}
