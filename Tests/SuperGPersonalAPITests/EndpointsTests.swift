import XCTest
@testable import SuperGPersonalAPI

final class EndpointsTests: XCTestCase {
    func testMVPPathsMatchOfficialREADME() throws {
        XCTAssertEqual(
            PersonalAPIEndpoints.token,
            "/personalapitoken-service/personal-api/personal-api-key/token"
        )
        XCTAssertEqual(PersonalAPIEndpoints.dailySleep, "/sleep-service/sleep/dailySleep")
        XCTAssertEqual(
            try PersonalAPIEndpoints.dailySteps(start: "2026-10-01", end: "2026-10-07"),
            "/usersummary-service/stats/steps/daily/2026-10-01/2026-10-07"
        )
        XCTAssertEqual(
            try PersonalAPIEndpoints.dailyHRV(date: "2026-10-29"),
            "/hrv-service/hrv/2026-10-29"
        )
        XCTAssertEqual(
            PersonalAPIEndpoints.bodyBatteryDaily,
            "/wellness-service/wellness/bodyBattery/reports/daily"
        )
        XCTAssertEqual(
            PersonalAPIEndpoints.dailySummaries,
            "/usersummary-service/v2/dailysummaries"
        )
        XCTAssertEqual(
            PersonalAPIEndpoints.searchActivities,
            "/activitylist-service/activities/search/activities"
        )
        XCTAssertEqual(
            try PersonalAPIEndpoints.downloadActivity(id: "123"),
            "/download-service/files/activity/123"
        )
        XCTAssertEqual(
            try PersonalAPIEndpoints.activity(id: "123"),
            "/activity-service/activity/123"
        )
    }

    func testRejectsPathTraversalInDates() {
        XCTAssertThrowsError(try PersonalAPIEndpoints.dailyHRV(date: "../admin")) { err in
            guard case PersonalAPIError.invalidDate = err else {
                return XCTFail("expected invalidDate, got \(err)")
            }
        }
        XCTAssertThrowsError(try PersonalAPIEndpoints.dailySteps(start: "2026-10-01", end: "2026/10/07"))
        XCTAssertThrowsError(try PersonalAPIEndpoints.dailyHRV(date: "2026-13-40"))
        XCTAssertThrowsError(try PersonalAPIPathValidation.isoDate("2026-10-01%2f.."))
    }

    func testRejectsUnsafeActivityIDs() {
        XCTAssertThrowsError(try PersonalAPIEndpoints.activity(id: "../1")) { err in
            guard case PersonalAPIError.invalidActivityID = err else {
                return XCTFail("expected invalidActivityID, got \(err)")
            }
        }
        XCTAssertThrowsError(try PersonalAPIEndpoints.downloadActivity(id: "12ab"))
        XCTAssertThrowsError(try PersonalAPIEndpoints.activity(id: "0"))
        XCTAssertThrowsError(try PersonalAPIEndpoints.activity(id: "-1"))
        XCTAssertNoThrow(try PersonalAPIEndpoints.activity(id: "42"))
    }

    func testInternationalBaseURLOnly() throws {
        XCTAssertEqual(
            PersonalAPIConfig.internationalBaseURL.absoluteString,
            "https://personal.connectapi.garmin.com"
        )
        XCTAssertThrowsError(
            try PersonalAPIConfig.validateBaseURL(URL(string: "https://personal.connectapi.garmin.cn")!)
        ) { error in
            guard case PersonalAPIError.chinaRegionRejected = error else {
                return XCTFail("expected chinaRegionRejected, got \(error)")
            }
        }
    }

    func testBearerUsableSkew() {
        let fresh = BearerToken(accessToken: "x", expiresAt: Date().timeIntervalSince1970 + 3600)
        XCTAssertTrue(fresh.isUsable())
        let stale = BearerToken(accessToken: "x", expiresAt: Date().timeIntervalSince1970 + 10)
        XCTAssertFalse(stale.isUsable())
    }
}
