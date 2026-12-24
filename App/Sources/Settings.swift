import SwiftUI
import UIKit

/// UserDefaults keys of the settings.
enum Settings {
    static let soundsKey = "sounds"
    static let hapticsKey = "haptics"
    static let colorblindKey = "colorblind"
    static let appearanceKey = "appearance"
    static let accentKey = "accent"
}

/// Settings › Appearance.
enum Appearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: Self { self }

    var name: LocalizedStringKey {
        switch self {
        case .system: "System"
        case .light: "Light"
        case .dark: "Dark"
        }
    }

    var interfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .system: .unspecified
        case .light: .light
        case .dark: .dark
        }
    }
}

/// Applies the appearance to the whole window, so an open sheet changes too
/// (preferredColorScheme leaves it behind when going back to System).
struct WindowAppearance: UIViewRepresentable {
    let appearance: Appearance

    func makeUIView(context: Context) -> StyleView { StyleView() }

    func updateUIView(_ view: StyleView, context: Context) {
        view.style = appearance.interfaceStyle
    }

    final class StyleView: UIView {
        var style: UIUserInterfaceStyle = .unspecified {
            didSet { window?.overrideUserInterfaceStyle = style }
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("not used") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            window?.overrideUserInterfaceStyle = style
        }
    }
}

/// Settings › Accent color: the same ten as the Android app (native/ui.js), each with a deeper
/// shade for the light theme.
enum Accent: String, CaseIterable, Identifiable {
    case teal, lime, violet, apricot, amber, sage, pink, coral, periwinkle, chalk

    var id: Self { self }

    var color: Color {
        switch self {
        case .teal: .dynamic(0x2e7266, 0x6bb6a3)
        case .lime: .dynamic(0x5a7000, 0xd4ee5e)
        case .violet: .dynamic(0x6a3fb8, 0xbb86fc)
        case .apricot: .dynamic(0x8f4e22, 0xe49c69)
        case .amber: .dynamic(0x7f5d00, 0xe0b84c)
        case .sage: .dynamic(0x2f7a34, 0x8bc48a)
        case .pink: .dynamic(0xa8346a, 0xe58fb4)
        case .coral: .dynamic(0xa34a30, 0xf0785a)
        case .periwinkle: .dynamic(0x3f55b8, 0x8fa8ff)
        case .chalk: .dynamic(0x1b1b1b, 0xf0eee8)
        }
    }

    /// For switches, whose white knob would vanish on dark-theme chalk.
    var control: Color {
        self == .chalk ? .dynamic(0x1b1b1b, 0x8e8e93) : color
    }

    var name: LocalizedStringKey {
        switch self {
        case .teal: "Teal"
        case .lime: "Lime"
        case .violet: "Violet"
        case .apricot: "Apricot"
        case .amber: "Amber"
        case .sage: "Sage"
        case .pink: "Pink"
        case .coral: "Coral"
        case .periwinkle: "Periwinkle"
        case .chalk: "Chalk"
        }
    }
}

extension Color {
    /// Text and icons on an accent-filled button: the accents are deep in light mode, pale in dark.
    static let onAccent = dynamic(0xffffff, 0x0a0a0a)
}

extension View {
    func onAccent() -> some View { foregroundStyle(Color.onAccent) }
}
