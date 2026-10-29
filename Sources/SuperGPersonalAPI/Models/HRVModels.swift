import Foundation

public struct DailyHRVResponse: Codable, Sendable, Equatable {
    public let hrvSummary: HRVSummary?
    public let lastNightAvg: Int?
    public let weeklyAvg: Int?
    public let status: String?

    public init(
        hrvSummary: HRVSummary? = nil,
        lastNightAvg: Int? = nil,
        weeklyAvg: Int? = nil,
        status: String? = nil
    ) {
        self.hrvSummary = hrvSummary
        self.lastNightAvg = lastNightAvg
        self.weeklyAvg = weeklyAvg
        self.status = status
    }

    public var resolvedLastNightAvg: Int? {
        hrvSummary?.lastNightAvg ?? lastNightAvg ?? hrvSummary?.weeklyAvg ?? weeklyAvg
    }

    public var resolvedStatus: String? { hrvSummary?.status ?? status }
}

public struct HRVSummary: Codable, Sendable, Equatable {
    public let lastNightAvg: Int?
    public let weeklyAvg: Int?
    public let status: String?

    public init(lastNightAvg: Int? = nil, weeklyAvg: Int? = nil, status: String? = nil) {
        self.lastNightAvg = lastNightAvg
        self.weeklyAvg = weeklyAvg
        self.status = status
    }
}
