import Foundation

/// Steps stats endpoint may return a bare array or an object with `values`/`entries`.
public struct DailyStepsResponse: Codable, Sendable, Equatable {
    public let days: [DailyStepsDay]

    public init(days: [DailyStepsDay]) {
        self.days = days
    }

    public init(from decoder: Decoder) throws {
        if let array = try? [DailyStepsDay](from: decoder) {
            days = array
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let values = try container.decodeIfPresent([DailyStepsDay].self, forKey: .values) {
            days = values
        } else if let entries = try container.decodeIfPresent([DailyStepsDay].self, forKey: .entries) {
            days = entries
        } else {
            days = []
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(days)
    }

    private enum CodingKeys: String, CodingKey { case values, entries }
}

public struct DailyStepsDay: Codable, Sendable, Equatable {
    public let calendarDate: String?
    public let totalSteps: Int?
    public let steps: Int?
    public let stepGoal: Int?
    public let goal: Int?

    public var resolvedSteps: Int? { totalSteps ?? steps }
    public var resolvedGoal: Int? { stepGoal ?? goal }

    public init(
        calendarDate: String? = nil,
        totalSteps: Int? = nil,
        steps: Int? = nil,
        stepGoal: Int? = nil,
        goal: Int? = nil
    ) {
        self.calendarDate = calendarDate
        self.totalSteps = totalSteps
        self.steps = steps
        self.stepGoal = stepGoal
        self.goal = goal
    }
}

/// Helper feed for steps fallback — never a home card.
public struct DailySummariesResponse: Codable, Sendable, Equatable {
    public let dailySummaries: [DailySummaryDay]?
    public let data: [DailySummaryDay]?

    public var days: [DailySummaryDay] { dailySummaries ?? data ?? [] }

    public init(dailySummaries: [DailySummaryDay]? = nil, data: [DailySummaryDay]? = nil) {
        self.dailySummaries = dailySummaries
        self.data = data
    }
}

public struct DailySummaryDay: Codable, Sendable, Equatable {
    public let calendarDate: String?
    public let totalSteps: Int?
    public let steps: Int?
    public let stepGoal: Int?

    public var resolvedSteps: Int? { totalSteps ?? steps }

    public init(
        calendarDate: String? = nil,
        totalSteps: Int? = nil,
        steps: Int? = nil,
        stepGoal: Int? = nil
    ) {
        self.calendarDate = calendarDate
        self.totalSteps = totalSteps
        self.steps = steps
        self.stepGoal = stepGoal
    }
}
