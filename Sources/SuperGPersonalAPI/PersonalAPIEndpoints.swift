import Foundation

/// Paths locked to garmin/connect-personal-api-python README (international host).
/// Path builders **throw** on unsafe segments so `../` etc. cannot be concatenated into URLs.
public enum PersonalAPIEndpoints {
    /// POST — Header: `Authorization: ApiKey <key>`
    public static let token = "/personalapitoken-service/personal-api/personal-api-key/token"

    /// GET — `?date=YYYY-MM-DD`
    public static let dailySleep = "/sleep-service/sleep/dailySleep"

    /// GET — `/usersummary-service/stats/steps/daily/{start}/{end}`
    public static func dailySteps(start: String, end: String) throws -> String {
        let s = try PersonalAPIPathValidation.isoDate(start)
        let e = try PersonalAPIPathValidation.isoDate(end)
        return "/usersummary-service/stats/steps/daily/\(s)/\(e)"
    }

    /// GET — `/hrv-service/hrv/{YYYY-MM-DD}`
    public static func dailyHRV(date: String) throws -> String {
        let d = try PersonalAPIPathValidation.isoDate(date)
        return "/hrv-service/hrv/\(d)"
    }

    /// GET — `?startDate=&endDate=`
    public static let bodyBatteryDaily = "/wellness-service/wellness/bodyBattery/reports/daily"

    /// GET — optional helper; not a home card
    public static let dailySummaries = "/usersummary-service/v2/dailysummaries"

    /// GET — `?start=&limit=&startDate=&endDate=`
    public static let searchActivities = "/activitylist-service/activities/search/activities"

    /// GET — activity detail
    public static func activity(id: String) throws -> String {
        let safe = try PersonalAPIPathValidation.activityID(id)
        return "/activity-service/activity/\(safe)"
    }

    /// GET — original activity file (ZIP / FIT)
    public static func downloadActivity(id: String) throws -> String {
        let safe = try PersonalAPIPathValidation.activityID(id)
        return "/download-service/files/activity/\(safe)"
    }
}
