import XCTest
@testable import SuperGPersonalAPI

/// Uses an isolated Keychain service name so tests do not clobber app credentials.
final class KeychainStoreTests: XCTestCase {
    private var store: KeychainStore!

    override func setUp() {
        super.setUp()
        store = KeychainStore(service: "com.superg.personal-api.tests.\(UUID().uuidString)")
    }

    override func tearDown() {
        try? store.clearCredentials()
        store = nil
        super.tearDown()
    }

    func testSaveReadDeleteAPIKey() throws {
        XCTAssertNil(try store.read(.apiKey))
        try store.save("test-key-value", account: .apiKey)
        XCTAssertEqual(try store.read(.apiKey), "test-key-value")
        try store.delete(.apiKey)
        XCTAssertNil(try store.read(.apiKey))
    }

    func testSaveLoadBearer() throws {
        let token = BearerToken(
            accessToken: "hdr.payload.sig",
            expiresAt: Date().timeIntervalSince1970 + 7200
        )
        try store.saveBearer(token)
        let loaded = try store.loadBearer()
        XCTAssertEqual(loaded?.accessToken, token.accessToken)
        XCTAssertEqual(loaded?.expiresAt, token.expiresAt)
    }

    func testClearCredentials() throws {
        try store.save("k", account: .apiKey)
        try store.saveBearer(
            BearerToken(accessToken: "t", expiresAt: Date().timeIntervalSince1970 + 1000)
        )
        try store.clearCredentials()
        XCTAssertNil(try store.read(.apiKey))
        XCTAssertNil(try store.loadBearer())
    }
}
