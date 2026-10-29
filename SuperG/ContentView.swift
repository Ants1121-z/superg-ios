import SwiftUI

struct ContentView: View {
    @StateObject private var home = HomeViewModel()
    @StateObject private var settings = SettingsViewModel()
    @State private var showSettings = false

    var body: some View {
        HomeView(viewModel: home, showSettings: $showSettings)
            .sheet(isPresented: $showSettings, onDismiss: {
                home.refreshAuthBarFromKeychain()
                Task { await home.loadAllCards() }
            }) {
                SettingsView(viewModel: settings)
            }
    }
}

#Preview {
    ContentView()
}
