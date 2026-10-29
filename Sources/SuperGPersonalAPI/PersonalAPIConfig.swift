import Foundation

/// International Personal API host only. CN accounts are rejected for MVP.
public enum PersonalAPIConfig {
    public static let internationalBaseURL = URL(string: "https://personal.connectapi.garmin.com")!

    /// Any host other than the international Personal API base is refused.
    public static func validateBaseURL(_ url: URL) throws {
        let host = (url.host ?? "").lowercased()
        let expected = (internationalBaseURL.host ?? "").lowercased()
        if host != expected {
            throw PersonalAPIError.chinaRegionRejected(host: host.isEmpty ? url.absoluteString : host)
        }
    }
}
