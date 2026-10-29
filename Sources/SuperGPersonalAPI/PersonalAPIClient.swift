import Foundation

/// Read-only Personal API client for MVP five cards (+ helpers).
/// Returns **Codable** models — no `Any` / JSONDictionary dumps on the home path.
public actor PersonalAPIClient {
    private var bearer: BearerToken
    private let baseURL: URL
    private let session: URLSession
    private let timeout: TimeInterval
    private let onUnauthorized: (@Sendable () async -> Void)?
    private let decoder: JSONDecoder

    public init(
        bearer: BearerToken,
        baseURL: URL = PersonalAPIConfig.internationalBaseURL,
        session: URLSession = .shared,
        timeout: TimeInterval = 30,
        onUnauthorized: (@Sendable () async -> Void)? = nil
    ) throws {
        try PersonalAPIConfig.validateBaseURL(baseURL)
        self.bearer = bearer
        self.baseURL = baseURL
        self.session = session
        self.timeout = timeout
        self.onUnauthorized = onUnauthorized
        self.decoder = JSONDecoder()
    }

    public func updateBearerToken(_ token: BearerToken) {
        self.bearer = token
    }

    // MARK: - MVP five cards

    public func dailySleep(date: String) async throws -> DailySleepResponse {
        let d = try PersonalAPIPathValidation.isoDate(date)
        return try await getDecoded(
            PersonalAPIEndpoints.dailySleep,
            query: ["date": d],
            as: DailySleepResponse.self
        )
    }

    public func dailySteps(start: String, end: String) async throws -> DailyStepsResponse {
        let path = try PersonalAPIEndpoints.dailySteps(start: start, end: end)
        return try await getDecoded(path, as: DailyStepsResponse.self)
    }

    public func dailyHRV(date: String) async throws -> DailyHRVResponse {
        let path = try PersonalAPIEndpoints.dailyHRV(date: date)
        return try await getDecoded(path, as: DailyHRVResponse.self)
    }

    public func bodyBattery(startDate: String, endDate: String) async throws -> BodyBatteryResponse {
        let s = try PersonalAPIPathValidation.isoDate(startDate)
        let e = try PersonalAPIPathValidation.isoDate(endDate)
        return try await getDecoded(
            PersonalAPIEndpoints.bodyBatteryDaily,
            query: ["startDate": s, "endDate": e],
            as: BodyBatteryResponse.self
        )
    }

    public func searchActivities(
        start: Int = 0,
        limit: Int = 20,
        startDate: String? = nil,
        endDate: String? = nil
    ) async throws -> ActivitySearchResponse {
        var query: [String: String] = [
            "start": String(start),
            "limit": String(limit),
        ]
        if let startDate {
            query["startDate"] = try PersonalAPIPathValidation.isoDate(startDate)
        }
        if let endDate {
            query["endDate"] = try PersonalAPIPathValidation.isoDate(endDate)
        }
        return try await getDecoded(
            PersonalAPIEndpoints.searchActivities,
            query: query,
            as: ActivitySearchResponse.self
        )
    }

    // MARK: - Helpers (not home cards)

    public func dailySummaries(startDate: String, endDate: String) async throws -> DailySummariesResponse {
        let s = try PersonalAPIPathValidation.isoDate(startDate)
        let e = try PersonalAPIPathValidation.isoDate(endDate)
        return try await getDecoded(
            PersonalAPIEndpoints.dailySummaries,
            query: ["startDate": s, "endDate": e],
            as: DailySummariesResponse.self
        )
    }

    public func activity(id: String) async throws -> ActivitySummary {
        let path = try PersonalAPIEndpoints.activity(id: id)
        return try await getDecoded(path, as: ActivitySummary.self)
    }

    public func downloadActivity(id: String) async throws -> Data {
        let path = try PersonalAPIEndpoints.downloadActivity(id: id)
        return try await getData(
            path,
            accept: "application/zip, application/x-zip-compressed, application/octet-stream"
        )
    }

    // MARK: - Transport

    private func getDecoded<T: Decodable>(
        _ path: String,
        query: [String: String] = [:],
        as type: T.Type
    ) async throws -> T {
        let data = try await getData(path, query: query, accept: "application/json")
        do {
            return try decoder.decode(T.self, from: data.isEmpty ? Data("{}".utf8) : data)
        } catch {
            throw PersonalAPIError.decoding(String(describing: error))
        }
    }

    private func getData(
        _ path: String,
        query: [String: String] = [:],
        accept: String
    ) async throws -> Data {
        guard bearer.isUsable() else {
            throw PersonalAPIError.tokenExpiredNeedsReauth
        }

        var components = URLComponents(
            url: baseURL.appendingAPIPath(path),
            resolvingAgainstBaseURL: false
        )!
        if !query.isEmpty {
            components.queryItems = query
                .map { URLQueryItem(name: $0.key, value: $0.value) }
                .sorted { $0.name < $1.name }
        }
        guard let url = components.url else {
            throw PersonalAPIError.decoding("bad URL for \(path)")
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(bearer.accessToken)", forHTTPHeaderField: "Authorization")
        request.setValue(accept, forHTTPHeaderField: "Accept")
        request.timeoutInterval = timeout

        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw PersonalAPIError.decoding("non-HTTP response")
        }
        if http.statusCode == 401 {
            await onUnauthorized?()
            throw PersonalAPIError.tokenExpiredNeedsReauth
        }
        guard (200..<300).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw PersonalAPIError.http(
                status: http.statusCode,
                method: "GET",
                path: path,
                body: body
            )
        }
        return data
    }
}

extension URL {
    func appendingAPIPath(_ path: String) -> URL {
        let trimmed = path.hasPrefix("/") ? String(path.dropFirst()) : path
        return URL(string: trimmed, relativeTo: self)!.absoluteURL
    }
}
