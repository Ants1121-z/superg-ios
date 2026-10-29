import SwiftUI

/// Home top bar: bind / refresh auth + compact date (density lock — no big empty date block).
struct AuthStatusBar: View {
    let state: AuthBarState
    @Binding var selectedDate: Date
    var onOpenSettings: () -> Void
    var onRefreshToken: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .center, spacing: 8) {
                Image(systemName: iconName)
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(1)
                Spacer(minLength: 8)
                DatePicker(
                    "",
                    selection: $selectedDate,
                    displayedComponents: .date
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .frame(maxWidth: 140)
            }

            HStack(spacing: 8) {
                Text("International")
                    .font(.caption2.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(Color.green.opacity(0.15)))
                Text(subtitle)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            HStack(spacing: 10) {
                Button("绑定 / 设置") { onOpenSettings() }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                Button("刷新 Token") { onRefreshToken() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                    .disabled({
                        if case .unbound = state { return true }
                        if case .refreshing = state { return true }
                        return false
                    }())
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.accentColor.opacity(0.08))
        )
    }

    private var iconName: String {
        switch state {
        case .unbound: return "link.badge.plus"
        case .keyPresentNeedsToken: return "key"
        case .ready: return "checkmark.shield.fill"
        case .refreshing: return "arrow.triangle.2.circlepath"
        case .needsReauth: return "exclamationmark.shield.fill"
        case .error: return "xmark.shield.fill"
        }
    }

    private var title: String {
        switch state {
        case .unbound: return "未绑定 Key"
        case .keyPresentNeedsToken: return "已存 Key · 待换 Token"
        case .ready: return "已鉴权"
        case .refreshing: return "刷新 Token…"
        case .needsReauth: return "需要重新鉴权"
        case .error: return "鉴权异常"
        }
    }

    private var subtitle: String {
        switch state {
        case .unbound:
            return "请粘贴国际服 Key。国行本期拒绑。"
        case .keyPresentNeedsToken:
            return "Key 在 Keychain。点「刷新 Token」显式换取。"
        case .ready(let expires):
            if let expires {
                return "JWT ≈ \(expires.formatted(date: .abbreviated, time: .shortened)) 过期 · 无 refresh"
            }
            return "JWT 有效 · 无 refresh"
        case .refreshing:
            return "显式重换中…"
        case .needsReauth(let message), .error(let message):
            return message
        }
    }
}
