import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SettingsViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("区域") {
                    LabeledContent("Garmin Connect") {
                        Text(viewModel.regionLabel)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.trailing)
                    }
                    Text(viewModel.regionNote)
                        .font(.footnote)
                        .foregroundStyle(.orange)
                    // No CN picker / toggle — deliberately omitted for MVP reject-bind.
                }

                Section("Personal API Key") {
                    SecureField("粘贴国际服 Personal API Key", text: $viewModel.apiKeyDraft)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button {
                        Task { await viewModel.saveAPIKey() }
                    } label: {
                        if viewModel.isBusy {
                            ProgressView()
                        } else {
                            Text("保存到 Keychain 并换 Token")
                        }
                    }
                    .disabled(viewModel.isBusy || viewModel.apiKeyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    LabeledContent("Keychain") {
                        Text(viewModel.hasStoredKey ? "已存 Key" : "未绑定")
                    }
                }

                Section("Bearer Token") {
                    if let exp = viewModel.tokenExpiresAt {
                        LabeledContent("过期时间") {
                            Text(exp.formatted(date: .abbreviated, time: .shortened))
                        }
                    } else {
                        Text("尚无可用 Token")
                            .foregroundStyle(.secondary)
                    }
                    Button("刷新 Token") {
                        Task { await viewModel.refreshToken() }
                    }
                    .disabled(viewModel.isBusy || !viewModel.hasStoredKey)
                    Text("JWT ≤24h，无 refresh。过期或 401 必须显式点此重换，禁止静默假死。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("清除 Key 与 Token", role: .destructive) {
                        viewModel.clearCredentials()
                    }
                }

                if let status = viewModel.statusMessage {
                    Section("状态") {
                        Text(status)
                    }
                }
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .onAppear { viewModel.reload() }
        }
    }
}
