import XCTest
@testable import SuperGPersonalAPI

final class ModelsDecodingTests: XCTestCase {
    func testDecodeSleep() throws {
        let json = """
        {"dailySleepDTO":{"sleepTimeSeconds":22980,"sleepScores":{"overallScore":75}}}
        """.data(using: .utf8)!
        let model = try JSONDecoder().decode(DailySleepResponse.self, from: json)
        XCTAssertEqual(model.dailySleepDTO?.sleepTimeSeconds, 22980)
        XCTAssertEqual(model.dailySleepDTO?.sleepScores?.resolvedOverall, 75)
    }

    func testDecodeStepsArray() throws {
        let json = """
        [{"calendarDate":"2026-10-29","totalSteps":13571,"stepGoal":10000}]
        """.data(using: .utf8)!
        let model = try JSONDecoder().decode(DailyStepsResponse.self, from: json)
        XCTAssertEqual(model.days.first?.resolvedSteps, 13571)
    }

    func testDecodeHRV() throws {
        let json = """
        {"hrvSummary":{"lastNightAvg":42,"status":"BALANCED"}}
        """.data(using: .utf8)!
        let model = try JSONDecoder().decode(DailyHRVResponse.self, from: json)
        XCTAssertEqual(model.resolvedLastNightAvg, 42)
    }

    func testDecodeBodyBattery() throws {
        let json = """
        [{"date":"2026-10-29","charged":47,"drained":37,"bodyBatteryValuesArray":[[1,80],[2,17]]}]
        """.data(using: .utf8)!
        let model = try JSONDecoder().decode(BodyBatteryResponse.self, from: json)
        XCTAssertEqual(model.reports.first?.currentLevel, 17)
    }

    func testDecodeActivitiesAndListLine() throws {
        let json = """
        [{"activityId":1,"activityName":"Morning Run","startTimeLocal":"2026-10-29T07:00:00",
          "distance":5200,"duration":1800,"activityType":{"typeKey":"running"}}]
        """.data(using: .utf8)!
        let model = try JSONDecoder().decode(ActivitySearchResponse.self, from: json)
        let line = model.activities[0].listLine
        XCTAssertTrue(line.contains("Morning Run"))
        XCTAssertTrue(line.contains("running"))
        XCTAssertFalse(line.contains("{"), "must not dump raw JSON")
    }
}
