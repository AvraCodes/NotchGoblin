// SecureStore.swift
//
// Big picture: the licence token, the trial marker and the clipboard encryption key live
// in the Keychain. Code asks a SecureStore, so unit tests can use an in-memory fake and
// never touch the real Keychain or trigger a Keychain prompt.
//
// Input:  a key name and bytes
// Output: the stored bytes, or nil when nothing is stored

import Foundation
import Security

protocol SecureStore: Sendable {
    func data(forKey key: String) throws -> Data?
    func set(_ data: Data, forKey key: String) throws
    func removeData(forKey key: String) throws
}

/// A Keychain call failed with this OSStatus. Logged by the caller, never shown with data.
struct SecureStoreError: Error, Equatable {
    let status: OSStatus
}

/// The real store: generic-password items in the login Keychain, one per key, under the
/// app's own service name so they never mix with other apps' items.
struct KeychainStore: SecureStore {
    let service: String

    init(service: String = "com.avracodes.NotchGoblin") {
        self.service = service
    }

    private func query(forKey key: String) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecUseDataProtectionKeychain as String: true,
        ]
    }

    func data(forKey key: String) throws -> Data? {
        var request = query(forKey: key)
        request[kSecReturnData as String] = true
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: AnyObject?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess else { throw SecureStoreError(status: status) }
        return result as? Data
    }

    // Update the item if it exists, otherwise add it. Items stay on this Mac only.
    func set(_ data: Data, forKey key: String) throws {
        let update = [kSecValueData as String: data]
        let status = SecItemUpdate(query(forKey: key) as CFDictionary, update as CFDictionary)
        if status == errSecSuccess { return }
        guard status == errSecItemNotFound else { throw SecureStoreError(status: status) }
        var add = query(forKey: key)
        add[kSecValueData as String] = data
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let addStatus = SecItemAdd(add as CFDictionary, nil)
        guard addStatus == errSecSuccess else { throw SecureStoreError(status: addStatus) }
    }

    func removeData(forKey key: String) throws {
        let status = SecItemDelete(query(forKey: key) as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecureStoreError(status: status)
        }
    }
}
