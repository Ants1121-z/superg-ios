import XCTest
@testable import SuperGPersonalAPI

final class AuthenticatorTests: XCTestCase {
    private var keychain: KeychainStore!
    private var session: URLSession!

    override func setUp() {
        super.setUp()
        keychain = KeychainStore(service: "com.superg.personal-api.auth-tests.\(UUID().uuidString)")
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        session = URLSession(configuration: config)
        MockURLProtocol.requestHandler = nil
        MockURLProtocol.lastRequest = nil
    }

    override func tearDown() {
        try? keychain.clearCredentials()
        MockURLProtocol.requestHandler = nil
        MockURLProtocol.lastRequest = nil
        session = nil
        keychain = nil
        super.tearDown()
    }

    /// Minimal unsigned JWT with exp far in the future (Authenticator only reads exp).
    private func makeJWT(exp: TimeInterval) -> String {
        let header = Data(#"{"alg":"none","typ":"JWT"}"#.utf8).base64URLEncodedString()
        let payloadObj: [String: Any] = ["exp": Int(exp)]
        let payloadData = try! JSONSerialization.data(withJSONObject: payloadObj)
        let payload = payloadData.base64URLEncodedString()
        return "\(header).\(payload).sig"
    }

    func testTokenExchangeRequestShaping() async throws {
        try keychain.save("my-personal-api-key", account: .apiKey)
        let exp = Date().timeIntervalSince1970 + 3600
        let jwt = makeJWT(exp: exp)

        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.httpMethod, "POST")
            XCTAssertEqual(
                request.url?.path,
                "/personalapitoken-service/personal-api/personal-api-key/token"
            )
            XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "ApiKey my-personal-api-key")
            XCTAssertEqual(request.value(forHTTPHeaderField: "Accept"), "*/*")
            return .init(statusCode: 200, headers: [:], body: Data(jwt.utf8))
        }

        let auth = PersonalAPIAuthenticator(session: session, keychain: keychain)
        let token = try await auth.obtainToken(forceRefresh: true)
        XCTAssertEqual(token.accessToken, jwt)
        XCTAssertEqual(token.expiresAt, Double(Int(exp)))
        XCTAssertNotNil(MockURLProtocol.lastRequest)
        let cached = try keychain.loadBearer()
        XCTAssertEqual(cached?.accessToken, jwt)
    }

    func testCachedTokenReusedWhenFresh() async throws {
        try keychain.save("k", account: .apiKey)
        let jwt = makeJWT(exp: Date().timeIntervalSince1970 + 7200)
        try keychain.saveBearer(BearerToken(accessToken: jwt, expiresAt: Date().timeIntervalSince1970 + 7200))

        var hitNetwork = false
        MockURLProtocol.requestHandler = { _ in
            hitNetwork = true
            return .init(statusCode: 500, headers: [:], body: Data())
        }

        let auth = PersonalAPIAuthenticator(session: session, keychain: keychain)
        let token = try await auth.obtainToken(forceRefresh: false)
        XCTAssertEqual(token.accessToken, jwt)
        XCTAssertFalse(hitNetwork, "fresh cache must not hit network")
    }

    func test401MapsToTokenExpiredNeedsReauth() async throws {
        try keychain.save("k", account: .apiKey)
        try keychain.saveBearer(
            BearerToken(accessToken: "stale", expiresAt: Date().timeIntervalSince1970 + 7200)
        )

        MockURLProtocol.requestHandler = { _ in
            .init(statusCode: 401, headers: [:], body: Data("unauthorized".utf8))
        }

        let auth = PersonalAPIAuthenticator(session: session, keychain: keychain)
        do {
            _ = try await auth.obtainToken(forceRefresh: true)
            XCTFail("expected throw")
        } catch let err as PersonalAPIError {
            XCTAssertEqual(err, .tokenExpiredNeedsReauth)
        }
        XCTAssertNil(try keychain.loadBearer(), "401 must clear bearer from Keychain")
    }

    func testClientGET401MapsToTokenExpiredNeedsReauth() async throws {
        let jwt = makeJWT(exp: Date().timeIntervalSince1970 + 7200)
        let bearer = BearerToken(accessToken: jwt, expiresAt: Date().timeIntervalSince1970 + 7200)

        MockURLProtocol.requestHandler = { request in
            XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer \(jwt)")
            return .init(statusCode: 401, headers: [:], body: Data())
        }

        final class Flag: @unchecked Sendable { var value = false }
        let unauthorizedFired = Flag()
        let client = try PersonalAPIClient(
            bearer: bearer,
            session: session,
            onUnauthorized: { unauthorizedFired.value = true }
        )
        do {
            _ = try await client.dailySleep(date: "2026-10-29")
            XCTFail("expected throw")
        } catch let err as PersonalAPIError {
            XCTAssertEqual(err, .tokenExpiredNeedsReauth)
        }
        XCTAssertTrue(unauthorizedFired.value)
    }
}

private extension Data {
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

