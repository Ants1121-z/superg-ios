import Foundation

public struct ActivitySearchResponse: Codable, Sendable, Equatable {
    public let activities: [ActivitySummary]

    public init(activities: [ActivitySummary]) {
        self.activities = activities
    }

    public init(from decoder: Decoder) throws {
        if let array = try? [ActivitySummary](from: decoder) {
            activities = array
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        activities = try container.decodeIfPresent([ActivitySummary].self, forKey: .activities) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(activities)
    }

    private enum CodingKeys: String, CodingKey { case activities }
}

public struct ActivitySummary: Codable, Sendable, Equatable, Identifiable {
    public var id: String { activityId.map(String.init) ?? activityName ?? UUID().uuidString }

    public let activityId: Int?
    public let activityName: String?
    public let startTimeLocal: String?
    public let distance: Double?
    public let duration: Double?
    public let activityType: ActivityTypeInfo?

    public init(
        activityId: Int? = nil,
        activityName: String? = nil,
        startTimeLocal: String? = nil,
        distance: Double? = nil,
        duration: Double? = nil,
        activityType: ActivityTypeInfo? = nil
    ) {
        self.activityId = activityId
        self.activityName = activityName
        self.startTimeLocal = startTimeLocal
        self.distance = distance
        self.duration = duration
        self.activityType = activityType
    }

    public var displayTitle: String {
        activityName ?? activityType?.typeKey ?? "活动"
    }

    public var displayType: String? { activityType?.typeKey }

    /// Distance in km if meters-like, else raw.
    public var displayDistance: String? {
        guard let distance else { return nil }
        if distance >= 100 {
            return String(format: "%.2f km", distance / 1000.0)
        }
        return String(format: "%.2f", distance)
    }

    public var displayDuration: String? {
        guard let duration else { return nil }
        let total = Int(duration)
        let h = total / 3600
        let m = (total % 3600) / 60
        if h > 0 { return String(format: "%dh%02dm", h, m) }
        return String(format: "%d min", m)
    }

    /// One-line summary: title · type · time · distance
    public var listLine: String {
        var parts: [String] = [displayTitle]
        if let t = displayType, t != displayTitle { parts.append(t) }
        if let time = startTimeLocal, !time.isEmpty { parts.append(time) }
        if let dist = displayDistance { parts.append(dist) }
        if let dur = displayDuration { parts.append(dur) }
        return parts.joined(separator: " · ")
    }
}

public struct ActivityTypeInfo: Codable, Sendable, Equatable {
    public let typeKey: String?
    public let typeId: Int?

    public init(typeKey: String? = nil, typeId: Int? = nil) {
        self.typeKey = typeKey
        self.typeId = typeId
    }
}
