import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Settings.hapticsKey) private var haptics = true
    @AppStorage(Settings.colorblindKey) private var colorblind = false
    @AppStorage(Settings.soundsKey) private var sounds = true
    @AppStorage(Settings.appearanceKey) private var appearance: Appearance = .system
    @AppStorage(Settings.accentKey) private var accent: Accent = .teal

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Sounds", systemImage: "speaker.wave.2", isOn: $sounds)
                    Toggle("Haptics", systemImage: "iphone.radiowaves.left.and.right", isOn: $haptics)
                } header: {
                    Text("Game")
                }
                Section {
                    Picker(selection: $appearance) {
                        ForEach(Appearance.allCases) { Text($0.name).tag($0) }
                    } label: {
                        Label("Appearance", systemImage: "circle.lefthalf.filled")
                    }
                    VStack(alignment: .leading, spacing: 14) {
                        LabeledContent {
                            Text(accent.name)
                        } label: {
                            Label("Accent color", systemImage: "paintpalette")
                        }
                        AccentSwatches(selection: $accent)
                    }
                    .padding(.vertical, 4)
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
            .tint(accent.control)
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // Not .confirmationAction: that fills the button with the accent and draws a pale
                // checkmark on it, which is hard to see in dark mode.
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
        }
        .tint(accent.color)
        .onChange(of: sounds) { _, on in
            if on { Sounds.shared.play(.correct) }
        }
    }

    private static var version: String {
        let info = Bundle.main.infoDictionary
        let v = info?["CFBundleShortVersionString"] as? String ?? "?"
        let b = info?["CFBundleVersion"] as? String ?? "?"
        return "\(v) (\(b))"
    }
}

/// The ten accents as round swatches, the chosen one checked.
private struct AccentSwatches: View {
    @Binding var selection: Accent

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 8) {
            ForEach(Accent.allCases) { accent in
                let selected = accent == selection
                Button {
                    withAnimation(.snappy(duration: 0.2)) { selection = accent }
                } label: {
                    Circle()
                        .fill(accent.color)
                        .frame(width: 34, height: 34)
                        .overlay {
                            if selected {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(Color.onAccent)
                            }
                        }
                        .padding(5)
                        .overlay { Circle().strokeBorder(accent.color, lineWidth: selected ? 2 : 0) }
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(accent.name))
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .sensoryFeedback(trigger: selection) { _, _ in Haptics.enabled ? .selection : nil }
    }
}
