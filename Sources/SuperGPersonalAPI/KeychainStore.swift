import Foundation
import Security

/// Stores Personal API Key + Bearer JWT in Keychain only (never UserDefaults / plist).
public struct KeychainStore: Sendable {
    public enum Account: String, Sendable {
        case apiKey = "garmin.personal.apiKey"
        case bearerToken = "garmin.personal.bearerToken"
        case bearerExpiresAt = "garmin.personal.bearerExpiresAt"
    }

    public let service: String

    public init(service: String = "com.superg.personal-api") {
        self.service = service
    }

    public func save(_ value: String, account: Account) throws {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account.rawValue,
        ]
        SecItemDelete(query as CFDictionary)
        var add = query
        add[kSecValueData as String] = data
        add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(add as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw PersonalAPIError.keychainFailure(status: status)
        }
    }

    public func read(_ account: Account) throws -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account.rawValue,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess, let data = item as? Data else {
            throw PersonalAPIError.keychainFailure(status: status)
        }
        return String(data: data, encoding: .utf8)
    }

    public func delete(_ account: Account) throws {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account.rawValue,
        ]
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw PersonalAPIError.keychainFailure(status: status)
        }
    }

    public func saveBearer(_ token: BearerToken) throws {
        try save(token.accessToken, account: .bearerToken)
        try save(String(token.expiresAt), account: .bearerExpiresAt)
    }

    public func loadBearer() throws -> BearerToken? {
        guard let access = try read(.bearerToken), !access.isEmpty else { return nil }
        guard let expRaw = try read(.bearerExpiresAt), let exp = TimeInterval(expRaw) else {
            return try BearerToken.fromJWT(access)
        }
        return BearerToken(accessToken: access, expiresAt: exp)
    }

    public func clearCredentials() throws {
        try delete(.apiKey)
        try delete(.bearerToken)
        try delete(.bearerExpiresAt)
    }
}
