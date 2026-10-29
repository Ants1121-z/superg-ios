import Foundation

/// Rejects path/query injection (`../`, slashes, non-ISO dates, non-numeric activity ids).
public enum PersonalAPIPathValidation {
    /// Returns a validated `YYYY-MM-DD` or throws.
    @discardableResult
    public static func isoDate(_ raw: String) throws -> String {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isSafePathSegment(value) else {
            throw PersonalAPIError.invalidDate(raw)
        }
        let parts = value.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count == 3,
              parts[0].count == 4, parts[1].count == 2, parts[2].count == 2,
              parts[0].allSatisfy(\.isNumber),
              parts[1].allSatisfy(\.isNumber),
              parts[2].allSatisfy(\.isNumber),
              let y = Int(parts[0]), let m = Int(parts[1]), let d = Int(parts[2])
        else {
            throw PersonalAPIError.invalidDate(raw)
        }
        var comps = DateComponents()
        comps.calendar = Calendar(identifier: .gregorian)
        comps.year = y
        comps.month = m
        comps.day = d
        guard comps.isValidDate else { throw PersonalAPIError.invalidDate(raw) }
        return value
    }

    /// Positive integer activity id as decimal digits only.
    @discardableResult
    public static func activityID(_ raw: String) throws -> String {
        let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isSafePathSegment(value),
              !value.isEmpty,
              value.allSatisfy(\.isNumber),
              let n = Int(value),
              n > 0
        else {
            throw PersonalAPIError.invalidActivityID(raw)
        }
        return value
    }

    /// Segment must not contain traversal or separators that could alter the URL path.
    public static func isSafePathSegment(_ value: String) -> Bool {
        if value.isEmpty { return false }
        if value.contains("..") { return false }
        if value.contains("/") || value.contains("\\") { return false }
        if value.contains("%") { return false }
        if value.contains("?") || value.contains("#") || value.contains("&") { return false }
        if value.contains(" ") { return false }
        return true
    }
}
