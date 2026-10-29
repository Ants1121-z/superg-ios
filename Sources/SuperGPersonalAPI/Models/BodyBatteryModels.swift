import Foundation

/// Body Battery daily reports — 身体电量（≠ 表电量）.
public struct BodyBatteryResponse: Codable, Sendable, Equatable {
    public let reports: [BodyBatteryDayReport]

    public init(reports: [BodyBatteryDayReport]) {
        self.reports = reports
    }

    public init(from decoder: Decoder) throws {
        if let array = try? [BodyBatteryDayReport](from: decoder) {
            reports = array
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        reports = try container.decodeIfPresent([BodyBatteryDayReport].self, forKey: .bodyBattery) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(reports)
    }

    private enum CodingKeys: String, CodingKey { case bodyBattery }
}

public struct BodyBatteryDayReport: Codable, Sendable, Equatable {
    public let date: String?
    public let charged: Int?
    public let drained: Int?
    public let bodyBatteryLevel: Int?
    /// Garmin often returns `[[timestampMillis, level], ...]`.
    public let bodyBatteryValuesArray: [[BodyBatteryPointValue]]?

    public init(
        date: String? = nil,
        charged: Int? = nil,
        drained: Int? = nil,
        bodyBatteryLevel: Int? = nil,
        bodyBatteryValuesArray: [[BodyBatteryPointValue]]? = nil
    ) {
        self.date = date
        self.charged = charged
        self.drained = drained
        self.bodyBatteryLevel = bodyBatteryLevel
        self.bodyBatteryValuesArray = bodyBatteryValuesArray
    }

    /// Latest sampled level, else explicit level field.
    public var currentLevel: Int? {
        if let last = bodyBatteryValuesArray?.last, let level = last.last?.intValue {
            return level
        }
        return bodyBatteryLevel
    }
}

/// Heterogeneous JSON number in BB value arrays.
public struct BodyBatteryPointValue: Codable, Sendable, Equatable {
    public let intValue: Int?

    public init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let i = try? c.decode(Int.self) {
            intValue = i
        } else if let d = try? c.decode(Double.self) {
            intValue = Int(d)
        } else {
            intValue = nil
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(intValue)
    }

    public init(intValue: Int?) { self.intValue = intValue }
}
