import SwiftUI

struct MetricCardView: View {
    let title: String
    let state: CardState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.subheadline.weight(.semibold))
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(.background))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .idle:
            Text("尚未加载")
                .foregroundStyle(.secondary)
        case .loading:
            HStack(spacing: 8) {
                ProgressView()
                Text("加载中…")
                    .foregroundStyle(.secondary)
            }
        case .empty(let message):
            Text(message)
                .foregroundStyle(.secondary)
        case .needsReauth(let message):
            Label(message, systemImage: "key.fill")
                .foregroundStyle(.orange)
                .font(.subheadline)
                .lineLimit(2)
        case .error(let message):
            Label(message, systemImage: "exclamationmark.triangle.fill")
                .foregroundStyle(.red)
                .font(.subheadline)
                .lineLimit(2)
        case .data(let summary, let detail):
            Text(summary)
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)
            if let detail, !detail.isEmpty {
                Text(detail)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
