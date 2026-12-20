import SwiftUI

@main
struct ColorGameApp: App {
    @State private var model = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .onAppear { Launch.apply(to: model) }
        }
    }
}
