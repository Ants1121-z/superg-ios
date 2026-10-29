import SwiftUI

/// Layout lock: top auth+date bar → five cards vertical 睡眠 → 步数 → HRV → Body Battery → 活动.
/// Spacing 12. dailysummaries never a sixth card.
struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Binding var showSettings: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    AuthStatusBar(
                        state: viewModel.authBar,
                        selectedDate: $viewModel.selectedDate,
                        onOpenSettings: { showSettings = true },
                        onRefreshToken: {
                            Task {
                                await viewModel.refreshToken()
                                await viewModel.loadAllCards()
                            }
                        }
                    )
                    .onChange(of: viewModel.selectedDate) { _, _ in
                        Task { await viewModel.loadAllCards() }
                    }

                    ForEach(HomeCardKind.homeOrder) { kind in
                        MetricCardView(
                            title: kind.title,
                            state: viewModel.cards[kind] ?? .idle
                        )
                    }
                }
                .padding(12)
            }
            .navigationTitle("SuperG")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await viewModel.loadAllCards() }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .overlay(alignment: .bottom) {
                if let banner = viewModel.banner {
                    Text(banner)
                        .font(.footnote)
                        .padding(10)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding(.bottom, 12)
                }
            }
            .onAppear {
                viewModel.onAppear()
            }
            .task {
                await viewModel.loadAllCards()
            }
        }
    }
}
