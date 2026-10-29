import Foundation
import SuperGPersonalAPI

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var apiKeyDraft: String = ""
    @Published var hasStoredKey: Bool = false
    @Published var tokenExpiresAt: Date?
    @Published var statusMessage: String?
    @Published var isBusy: Bool = false

    /// Region is fixed to International for MVP — no CN bind path.
    let regionLabel = "International（personal.connectapi.garmin.com）"
    let regionNote = "本期国行拒绑：不提供 .cn 入口。"

    private let authenticator: PersonalAPIAuthenticator
    private let keychain: KeychainStore

    init(
        authenticator: PersonalAPIAuthenticator? = nil,
        keychain: KeychainStore = KeychainStore()
    ) {
        self.keychain = keychain
        // Non-throwing international authenticator — no try!
        self.authenticator = authenticator ?? PersonalAPIAuthenticator(keychain: keychain)
    }

    func reload() {
        do {
            hasStoredKey = !(try keychain.read(.apiKey) ?? "").isEmpty
            if let bearer = try keychain.loadBearer() {
                tokenExpiresAt = Date(timeIntervalSince1970: bearer.expiresAt)
            } else {
                tokenExpiresAt = nil
            }
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func saveAPIKey() async {
        let trimmed = apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            statusMessage = "请粘贴 Personal API Key"
            return
        }
        isBusy = true
        defer { isBusy = false }
        do {
            try await authenticator.storeAPIKey(trimmed)
            apiKeyDraft = ""
            hasStoredKey = true
            statusMessage = "Key 已写入 Keychain（非明文配置）"
            let token = try await authenticator.obtainToken(forceRefresh: true)
            tokenExpiresAt = Date(timeIntervalSince1970: token.expiresAt)
            statusMessage = "Key 已保存，Token 已换取"
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func refreshToken() async {
        isBusy = true
        defer { isBusy = false }
        do {
            let token = try await authenticator.obtainToken(forceRefresh: true)
            tokenExpiresAt = Date(timeIntervalSince1970: token.expiresAt)
            statusMessage = "Token 已刷新（显式重换）"
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    func clearCredentials() {
        do {
            try keychain.clearCredentials()
            hasStoredKey = false
            tokenExpiresAt = nil
            statusMessage = "已清除 Keychain 中的 Key 与 Token"
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
