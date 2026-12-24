import UIKit

/// Taps, the last 10 seconds and the end of a game. Off in Settings › Haptics.
@MainActor
enum Haptics {
    static var enabled: Bool { UserDefaults.standard.object(forKey: Settings.hapticsKey) as? Bool ?? true }

    static func correct() {
        guard enabled else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func tick() {
        guard enabled else { return }
        UISelectionFeedbackGenerator().selectionChanged()
    }

    static func gameOver() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    static func newBest() {
        guard enabled else { return }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
