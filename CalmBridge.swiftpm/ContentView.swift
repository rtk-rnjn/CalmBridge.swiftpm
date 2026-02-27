import SwiftUI

// MARK: - Main Content View
struct ContentView: View {
    @State private var currentState: AppState = .home
    @State private var vaultItems: [AnchorItem] = []
    
    var body: some View {
        ZStack {
            AmbientBackground()
                .ignoresSafeArea()
            
            Group {
                switch currentState {
                case .home:
                    HomeView(currentState: $currentState)
                case .selfPanic:
                    SelfPanicFlow(currentState: $currentState)
                case .helpingOther:
                    HelpingOtherFlow(currentState: $currentState)
                case .vault:
                    VaultView(currentState: $currentState, items: $vaultItems)
                default:
                    EmptyView()
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.95)))
        }
        .animation(AppTheme.slowAnimation, value: currentState)
        .onAppear {
            loadVault()
        }
    }
    
    func loadVault() {
        if let data = UserDefaults.standard.data(forKey: "AnchorVault"),
           let decoded = try? JSONDecoder().decode([AnchorItem].self, from: data) {
            vaultItems = decoded
        }
    }
}
