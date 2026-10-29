import Foundation

public enum PersonalAPIError: Error, Equatable, Sendable {
    case missingAPIKey
    case chinaRegionRejected(host: String)
    case keychainFailure(status: OSStatus)
    case invalidTokenResponse
    case tokenExpiredNeedsReauth
    case http(status: Int, method: String, path: String, body: String)
    case decoding(String)
    case invalidActivityID(String)
    case invalidDate(String)
    case authenticatorUnavailable(String)
}

extension PersonalAPIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "未找到 Personal API Key。请重新绑定国际服 Key。"
        case .chinaRegionRejected(let host):
            return "本期不支持国行账号（host=\(host)）。请使用国际服 personal.connectapi.garmin.com。"
        case .keychainFailure(let status):
            return "Keychain 读写失败（status=\(status)）。"
        case .invalidTokenResponse:
            return "换 token 响应不是带 exp 的 JWT。"
        case .tokenExpiredNeedsReauth:
            return "Bearer token 已过期或失效，请显式重新换取 Key/token。"
        case .http(let status, let method, let path, _):
            if status == 401 {
                return "鉴权失败（401 \(method) \(path)）。请重新绑定 Key 并换取 token。"
            }
            return "HTTP \(status) \(method) \(path)"
        case .decoding(let detail):
            return "解码失败：\(detail)"
        case .invalidActivityID(let id):
            return "activityId 非法：\(id)"
        case .invalidDate(let value):
            return "日期非法（需 YYYY-MM-DD，且不可含路径字符）：\(value)"
        case .authenticatorUnavailable(let detail):
            return "鉴权组件不可用：\(detail)"
        }
    }
}
