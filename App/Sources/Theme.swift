import ColorEngine
import SwiftUI
import UIKit

/// The app's colours (same as the web game and the Android app). Each has a light and a dark value.
extension Color {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xff) / 255, green: CGFloat((v >> 8) & 0xff) / 255,
                           blue: CGFloat(v & 0xff) / 255, alpha: 1)
        })
    }

    /// Screen background.
    static let appBackground = dynamic(0xf0eee8, 0x1b1b1b)
    /// Cards and stat tiles.
    static let card = dynamic(0xffffff, 0x262626)
    static let textSecondary = dynamic(0x6f6d67, 0x9a9a9f)
    /// The timer in its last 10 seconds.
    static let danger = dynamic(0xc8324f, 0xff8fa8)

    init(_ rgb: RGB) {
        self.init(red: Double(rgb.r) / 255, green: Double(rgb.g) / 255, blue: Double(rgb.b) / 255)
    }
}

extension Font {
    /// Big rounded digits for scores and the timer.
    static func digits(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }
}

/// Pastel tiles for the home screen's decorative grid (one is lighter, like a board).
enum Deco {
    static let tiles: [UInt32] = [0xf4a7c0, 0xf6c9a0, 0xf2e09a, 0xb9e7a8, 0xa2dae6, 0xb8b5f0, 0xefc5fb, 0xf4a7c0,
                                  0xf6c9a0, 0xf2e09a, 0xb9e7a8, 0xa2dae6, 0xb8b5f0, 0xdbaeea, 0xb9e7a8, 0xa2dae6]
    static let oddIndex = 6

    static func color(_ i: Int) -> Color {
        let v = tiles[i]
        let c = Color(RGB(Int((v >> 16) & 0xff), Int((v >> 8) & 0xff), Int(v & 0xff)))
        return i == oddIndex ? c.opacity(0.6) : c
    }
}
