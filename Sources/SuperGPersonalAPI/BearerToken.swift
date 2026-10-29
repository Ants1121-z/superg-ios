import Foundation

public struct BearerToken: Equatable, Sendable {
    public let accessToken: String
    /// Seconds since epoch (`exp` claim).
    public let expiresAt: TimeInterval

    public init(accessToken: String, expiresAt: TimeInterval) {
        self.accessToken = accessToken
        self.expiresAt = expiresAt
    }

    public func isUsable(now: TimeInterval = Date().timeIntervalSince1970, skew: TimeInterval = 60) -> Bool {
        expiresAt - now > skew
    }

    /// Parse JWT payload without signature verification (same approach as official Python client).
    public static func fromJWT(_ jwt: String) throws -> BearerToken {
        let trimmed = jwt.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count >= 2 else { throw PersonalAPIError.invalidTokenResponse }
        var payload = String(parts[1])
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        let pad = (4 - payload.count % 4) % 4
        if pad > 0 { payload += String(repeating: "=", count: pad) }
        guard let data = Data(base64Encoded: payload),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let exp = Self.expValue(json["exp"])
        else {
            throw PersonalAPIError.invalidTokenResponse
        }
        return BearerToken(accessToken: trimmed, expiresAt: exp)
    }

    private static func expValue(_ raw: Any?) -> TimeInterval? {
        if let v = raw as? TimeInterval { return v }
        if let v = raw as? Double { return v }
        if let v = raw as? Int { return TimeInterval(v) }
        if let v = raw as? NSNumber { return v.doubleValue }
        return nil
    }
}
