import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage(Settings.appearanceKey) private var appearance: Appearance = .system
    @AppStorage(Settings.accentKey) private var accent: Accent = .teal

    var body: some View {
        @Bindable var model = model
        ZStack {
            Color.appBackground.ignoresSafeArea()
            WindowAppearance(appearance: appearance).accessibilityHidden(true)
            switch model.screen {
            case .home:
                HomeView()
                    .transition(.opacity)
            case .play:
                if let session = model.session {
                    PlayView(session: session)
                        .transition(.opacity)
                }
            case .over:
                if let summary = model.summary {
                    GameOverView(summary: summary)
                        .transition(.opacity)
                }
            }
        }
        .animation(.easeOut(duration: 0.2), value: model.screen)
        .tint(accent.color)
        .sheet(isPresented: $model.showSettings) {
            SettingsView()
        }
        .onChange(of: scenePhase) { _, phase in
            // Going to the background (or the app switcher) pauses the game.
            if phase != .active { model.session?.pause() }
        }
    }
}
