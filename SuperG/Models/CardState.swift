import Foundation

/// UI state for one of the five home metric cards.
enum CardState: Equatable {
    case idle
    case loading
    case empty(message: String)
    case needsReauth(message: String)
    case error(message: String)
    case data(summary: String, detail: String?)
}

enum HomeCardKind: String, CaseIterable, Identifiable {
    case sleep
    case steps
    case hrv
    case bodyBattery
    case activities

    var id: String { rawValue }

    /// Display order locked by 话匣子: 睡眠 → 步数 → HRV → Body Battery → 活动
    static var homeOrder: [HomeCardKind] { [.sleep, .steps, .hrv, .bodyBattery, .activities] }

    /// Card title. Body Battery must state 身体电量≠表电量.
    var title: String {
        switch self {
        case .sleep: return "睡眠"
        case .steps: return "步数"
        case .hrv: return "HRV"
        case .bodyBattery: return "身体电量（≠表电量）"
        case .activities: return "活动"
        }
    }
}

enum AuthBarState: Equatable {
    case unbound
    case keyPresentNeedsToken
    case ready(expiresAt: Date?)
    case refreshing
    case needsReauth(message: String)
    case error(message: String)
}
