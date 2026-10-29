import Foundation
import SuperGPersonalAPI

/// Drives Home: auth bar + five cards. dailysummaries is a data feed only (no sixth card).
@MainActor
final class HomeViewModel: ObservableObject {
    @Published var selectedDate: Date = Date()
    @Published var authBar: AuthBarState = .unbound
    @Published var cards: [HomeCardKind: CardState] = [
        .sleep: .idle,
        .steps: .idle,
        .hrv: .idle,
        .bodyBattery: .idle,
        .activities: .idle,
    ]
    @Published var banner: String?

    private let authenticator: PersonalAPIAuthenticator
    private let keychain: KeychainStore
    private var client: PersonalAPIClient?

    private let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = .current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    init(
        authenticator: PersonalAPIAuthenticator? = nil,
        keychain: KeychainStore = KeychainStore()
    ) {
        self.keychain = keychain
        // Non-throwing international authenticator — no try!
        self.authenticator = authenticator ?? PersonalAPIAuthenticator(keychain: keychain)
    }

    var selectedDateISO: String { dayFormatter.string(from: selectedDate) }

    func onAppear() {
        refreshAuthBarFromKeychain()
    }

    func refreshAuthBarFromKeychain() {
        do {
            let key = try keychain.read(.apiKey)
            if key == nil || key?.isEmpty == true {
                authBar = .unbound
                return
            }
            if let bearer = try keychain.loadBearer(), bearer.isUsable() {
                authBar = .ready(expiresAt: Date(timeIntervalSince1970: bearer.expiresAt))
                client = try? PersonalAPIClient(
                    bearer: bearer,
                    onUnauthorized: { [weak self] in
                        await self?.handleUnauthorized()
                    }
                )
            } else {
                authBar = .keyPresentNeedsToken
                client = nil
            }
        } catch {
            authBar = .error(message: error.localizedDescription)
        }
    }

    func refreshToken() async {
        authBar = .refreshing
        banner = nil
        do {
            let token = try await authenticator.obtainToken(forceRefresh: true)
            client = try PersonalAPIClient(
                bearer: token,
                onUnauthorized: { [weak self] in
                    await self?.handleUnauthorized()
                }
            )
            authBar = .ready(expiresAt: Date(timeIntervalSince1970: token.expiresAt))
            banner = "Token 已刷新"
        } catch let err as PersonalAPIError {
            applyAuthError(err)
        } catch {
            authBar = .error(message: error.localizedDescription)
        }
    }

    func loadAllCards() async {
        refreshAuthBarFromKeychain()
        if case .unbound = authBar {
            setAllCards(.empty(message: "请先在设置中绑定国际服 Personal API Key"))
            return
        }

        if client == nil {
            do {
                let token = try await authenticator.obtainToken(forceRefresh: false)
                client = try PersonalAPIClient(
                    bearer: token,
                    onUnauthorized: { [weak self] in
                        await self?.handleUnauthorized()
                    }
                )
                authBar = .ready(expiresAt: Date(timeIntervalSince1970: token.expiresAt))
            } catch let err as PersonalAPIError {
                applyAuthError(err)
                setAllCards(.needsReauth(message: err.localizedDescription))
                return
            } catch {
                authBar = .error(message: error.localizedDescription)
                setAllCards(.error(message: error.localizedDescription))
                return
            }
        }

        guard let client else { return }
        let date = selectedDateISO
        for kind in HomeCardKind.homeOrder {
            cards[kind] = .loading
        }

        // Helper feed only — NEVER a sixth card.
        let summariesTask = Task { () -> DailySummariesResponse? in
            try? await client.dailySummaries(startDate: date, endDate: date)
        }

        async let sleepR = loadSleep(client, date: date)
        async let stepsR = loadSteps(client, date: date, summaries: await summariesTask.value)
        async let hrvR = loadHRV(client, date: date)
        async let bbR = loadBodyBattery(client, date: date)
        async let actR = loadActivities(client, date: date)

        cards[.sleep] = await sleepR
        cards[.steps] = await stepsR
        cards[.hrv] = await hrvR
        cards[.bodyBattery] = await bbR
        cards[.activities] = await actR
    }

    private func setAllCards(_ state: CardState) {
        for kind in HomeCardKind.homeOrder {
            cards[kind] = state
        }
    }

    private func handleUnauthorized() async {
        try? await authenticator.markTokenInvalid()
        client = nil
        authBar = .needsReauth(message: "Token 失效，请点「刷新 Token」重新换取")
        setAllCards(.needsReauth(message: "需要重新鉴权"))
    }

    private func applyAuthError(_ err: PersonalAPIError) {
        switch err {
        case .missingAPIKey:
            authBar = .unbound
        case .tokenExpiredNeedsReauth:
            authBar = .needsReauth(message: err.localizedDescription)
        case .http(let status, _, _, _) where status == 401:
            authBar = .needsReauth(message: err.localizedDescription)
        case .chinaRegionRejected(_):
            authBar = .error(message: err.localizedDescription)
        default:
            authBar = .error(message: err.localizedDescription)
        }
    }

    // MARK: - Card loaders (Codable only)

    private func loadSleep(_ client: PersonalAPIClient, date: String) async -> CardState {
        do {
            let model = try await client.dailySleep(date: date)
            return CardPresenters.sleep(model, dateHint: date)
        } catch let err as PersonalAPIError {
            return mapFetchError(err)
        } catch {
            return .error(message: error.localizedDescription)
        }
    }

    private func loadSteps(
        _ client: PersonalAPIClient,
        date: String,
        summaries: DailySummariesResponse?
    ) async -> CardState {
        do {
            let model = try await client.dailySteps(start: date, end: date)
            let fromSteps = CardPresenters.steps(model, dateHint: date)
            if case .empty = fromSteps, let summaries {
                return CardPresenters.stepsFromSummaries(summaries, dateHint: date)
            }
            return fromSteps
        } catch let err as PersonalAPIError {
            if let summaries {
                let fallback = CardPresenters.stepsFromSummaries(summaries, dateHint: date)
                if case .data = fallback { return fallback }
            }
            return mapFetchError(err)
        } catch {
            return .error(message: error.localizedDescription)
        }
    }

    private func loadHRV(_ client: PersonalAPIClient, date: String) async -> CardState {
        do {
            let model = try await client.dailyHRV(date: date)
            return CardPresenters.hrv(model, dateHint: date)
        } catch let err as PersonalAPIError {
            return mapFetchError(err)
        } catch {
            return .error(message: error.localizedDescription)
        }
    }

    private func loadBodyBattery(_ client: PersonalAPIClient, date: String) async -> CardState {
        do {
            let model = try await client.bodyBattery(startDate: date, endDate: date)
            return CardPresenters.bodyBattery(model, dateHint: date)
        } catch let err as PersonalAPIError {
            return mapFetchError(err)
        } catch {
            return .error(message: error.localizedDescription)
        }
    }

    private func loadActivities(_ client: PersonalAPIClient, date: String) async -> CardState {
        do {
            let model = try await client.searchActivities(
                start: 0,
                limit: 20,
                startDate: date,
                endDate: date
            )
            return CardPresenters.activities(model, dateHint: date)
        } catch let err as PersonalAPIError {
            return mapFetchError(err)
        } catch {
            return .error(message: error.localizedDescription)
        }
    }

    private func mapFetchError(_ err: PersonalAPIError) -> CardState {
        switch err {
        case .tokenExpiredNeedsReauth:
            return .needsReauth(message: err.localizedDescription)
        case .http(let status, _, _, _) where status == 401:
            return .needsReauth(message: err.localizedDescription)
        default:
            return .error(message: err.localizedDescription)
        }
    }
}

/// Maps Codable API models → card UI strings (no JSON dictionaries).
enum CardPresenters {
    static func sleep(_ model: DailySleepResponse, dateHint: String) -> CardState {
        guard let dto = model.dailySleepDTO, let seconds = dto.sleepTimeSeconds else {
            return .empty(message: "当日无睡眠数据")
        }
        let h = seconds / 3600
        let m = (seconds % 3600) / 60
        var summary = String(format: "%d小时%02d分", h, m)
        if let score = dto.sleepScores?.resolvedOverall {
            summary += " · 评分 \(score)"
        }
        return .data(summary: summary, detail: dateHint)
    }

    static func steps(_ model: DailyStepsResponse, dateHint: String) -> CardState {
        guard let day = model.days.first, let steps = day.resolvedSteps else {
            return .empty(message: "当日无步数")
        }
        var detail = dateHint
        if let goal = day.resolvedGoal, goal > 0 {
            detail = "目标 \(goal) · \(dateHint)"
        }
        return .data(summary: "\(steps) 步", detail: detail)
    }

    static func stepsFromSummaries(_ model: DailySummariesResponse, dateHint: String) -> CardState {
        guard let day = model.days.first, let steps = day.resolvedSteps else {
            return .empty(message: "当日无步数")
        }
        var detail = dateHint
        if let goal = day.stepGoal, goal > 0 {
            detail = "目标 \(goal) · \(dateHint)"
        }
        return .data(summary: "\(steps) 步", detail: detail)
    }

    static func hrv(_ model: DailyHRVResponse, dateHint: String) -> CardState {
        guard let avg = model.resolvedLastNightAvg else {
            return .empty(message: "当日无 HRV")
        }
        let detail = [model.resolvedStatus, dateHint]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: " · ")
        return .data(summary: "\(avg) ms", detail: detail)
    }

    static func bodyBattery(_ model: BodyBatteryResponse, dateHint: String) -> CardState {
        guard let report = model.reports.first, let level = report.currentLevel else {
            return .empty(message: "当日无身体电量")
        }
        var parts: [String] = ["身体电量≠表电量"]
        if let charged = report.charged { parts.append("+\(charged)") }
        if let drained = report.drained { parts.append("-\(drained)") }
        parts.append(dateHint)
        return .data(summary: "\(level) / 100", detail: parts.joined(separator: " · "))
    }

    static func activities(_ model: ActivitySearchResponse, dateHint: String) -> CardState {
        let list = model.activities
        if list.isEmpty { return .empty(message: "当日无活动") }
        let lines = list.prefix(3).map(\.listLine)
        let summary = "\(list.count) 条活动"
        let detail = lines.isEmpty ? dateHint : lines.joined(separator: "\n")
        return .data(summary: summary, detail: detail)
    }
}
