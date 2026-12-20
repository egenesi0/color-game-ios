import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Settings.hapticsKey) private var haptics = true
    @AppStorage(Settings.colorblindKey) private var colorblind = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Haptics", systemImage: "iphone.radiowaves.left.and.right", isOn: $haptics)
                } header: {
                    Text("Game")
                }
                Section {
                    Toggle("Colorblind mode", systemImage: "eye", isOn: $colorblind)
                } header: {
                    Text("Look")
                } footer: {
                    Text("The odd tile differs only in brightness, never in hue, so you can spot it with any kind of color vision.")
                }
                Section {
                    LabeledContent("Version", value: Self.version)
                } header: {
                    Text("About")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
        }
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary
        let v = info?["CFBundleShortVersionString"] as? String ?? "?"
        let b = info?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }
}
