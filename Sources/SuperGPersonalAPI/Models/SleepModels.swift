import Foundation

public struct DailySleepResponse: Codable, Sendable, Equatable {
    public let dailySleepDTO: DailySleepDTO?

    public init(dailySleepDTO: DailySleepDTO?) {
        self.dailySleepDTO = dailySleepDTO
    }
}

public struct DailySleepDTO: Codable, Sendable, Equatable {
    public let calendarDate: String?
    public let sleepTimeSeconds: Int?
    public let deepSleepSeconds: Int?
    public let lightSleepSeconds: Int?
    public let remSleepSeconds: Int?
    public let awakeSleepSeconds: Int?
    public let sleepScores: SleepScores?

    public init(
        calendarDate: String? = nil,
        sleepTimeSeconds: Int? = nil,
        deepSleepSeconds: Int? = nil,
        lightSleepSeconds: Int? = nil,
        remSleepSeconds: Int? = nil,
        awakeSleepSeconds: Int? = nil,
        sleepScores: SleepScores? = nil
    ) {
        self.calendarDate = calendarDate
        self.sleepTimeSeconds = sleepTimeSeconds
        self.deepSleepSeconds = deepSleepSeconds
        self.lightSleepSeconds = lightSleepSeconds
        self.remSleepSeconds = remSleepSeconds
        self.awakeSleepSeconds = awakeSleepSeconds
        self.sleepScores = sleepScores
    }
}

public struct SleepScores: Codable, Sendable, Equatable {
    public let overallScore: Int?
    public let overall: Int?

    public var resolvedOverall: Int? { overallScore ?? overall }

    public init(overallScore: Int? = nil, overall: Int? = nil) {
        self.overallScore = overallScore
        self.overall = overall
    }
}
