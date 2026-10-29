import Foundation

/// Exchanges Personal API Key for a Bearer JWT and persists both in Keychain.
/// No refresh token — on expiry the caller must re-run obtain (explicit UI).
public actor PersonalAPIAuthenticator {
    private let baseURL: URL
    private let session: URLSession
    private let keychain: KeychainStore
    private let timeout: TimeInterval

    /// International-host authenticator (non-throwing). Use this from App ViewModels.
    public init(
        session: URLSession = .shared,
        keychain: KeychainStore = KeychainStore(),
        timeout: TimeInterval = 30
    ) {
        self.baseURL = PersonalAPIConfig.internationalBaseURL
        self.session = session
        self.keychain = keychain
        self.timeout = timeout
    }

    /// Custom base URL — rejects non-international hosts.
    public init(
        baseURL: URL,
        session: URLSession = .shared,
        keychain: KeychainStore = KeychainStore(),
        timeout: TimeInterval = 30
    ) throws {
        try PersonalAPIConfig.validateBaseURL(baseURL)
        self.baseURL = baseURL
        self.session = session
        self.keychain = keychain
        self.timeout = timeout
    }

    public func storeAPIKey(_ apiKey: String) throws {
        let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw PersonalAPIError.missingAPIKey }
        try keychain.save(trimmed, account: .apiKey)
    }

    public func loadAPIKey() throws -> String? {
        try keychain.read(.apiKey)
    }

    /// Return a usable cached token, or exchange the Key for a new JWT.
    @discardableResult
    public func obtainToken(forceRefresh: Bool = false) async throws -> BearerToken {
        let apiKey = try keychain.read(.apiKey)?.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let apiKey, !apiKey.isEmpty else { throw PersonalAPIError.missingAPIKey }

        if !forceRefresh, let cached = try keychain.loadBearer(), cached.isUsable() {
            return cached
        }

        var request = URLRequest(url: baseURL.appendingAPIPath(PersonalAPIEndpoints.token))
        request.httpMethod = "POST"
        request.setValue("ApiKey \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("*/*", forHTTPHeaderField: "Accept")
        request.timeoutInterval = timeout

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw PersonalAPIError.invalidTokenResponse
        }
        let body = String(data: data, encoding: .utf8) ?? ""
        if http.statusCode == 401 {
            try markTokenInvalid()
            throw PersonalAPIError.tokenExpiredNeedsReauth
        }
        guard (200..<300).contains(http.statusCode) else {
            throw PersonalAPIError.http(
                status: http.statusCode,
                method: "POST",
                path: PersonalAPIEndpoints.token,
                body: body
            )
        }
        let token = try BearerToken.fromJWT(body)
        try keychain.saveBearer(token)
        return token
    }

    /// Call when a data GET returns 401 — clear bearer and surface reauth (do not silently loop).
    public func markTokenInvalid() throws {
        try keychain.delete(.bearerToken)
        try keychain.delete(.bearerExpiresAt)
    }

    /// Test/helpers: last token request would hit this URL.
    public var tokenEndpointURL: URL {
        baseURL.appendingAPIPath(PersonalAPIEndpoints.token)
    }
}
