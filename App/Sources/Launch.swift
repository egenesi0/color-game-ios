import Foundation

/// Launch arguments used by CI to open the app on a given screen for screenshots
/// (scripts/screenshots.sh). With -screen, the app uses a throwaway store.
///   -screen home|play|over|settings   -seed 42   -demoMoves 12   -colorblind 1
enum Launch {
    static let arguments = ProcessInfo.processInfo.arguments

    static func value(_ name: String) -> String? {
        guard let i = arguments.firstIndex(of: "-" + name), i + 1 < arguments.count else { return nil }
        return arguments[i + 1]
    }

    static var screen: String? { value("screen") }
    static var isScreenshot: Bool { screen != nil }
    static var seed: UInt64 { value("seed").flatMap { UInt64($0) } ?? 7 }
    static var demoMoves: Int { value("demoMoves").flatMap { Int($0) } ?? 0 }

    /// A fresh store for each screenshot run.
    static var screenshotDefaults: UserDefaults {
        let d = UserDefaults(suiteName: "screenshots")!
        d.removePersistentDomain(forName: "screenshots")
        return d
    }

    @MainActor
    static func apply(to model: AppModel) {
        guard let screen else { return }
        model.demoStats()
        switch screen {
        case "play":
            model.startGame(seed: seed)
            model.session?.demoPlay(demoMoves, timeLeft: 42)
        case "over":
            model.startGame(seed: seed)
            model.session?.demoPlay(demoMoves, timeLeft: 31)
            model.session?.demoWrongTap()
        case "settings":
            model.showSettings = true
        default:
            break
        }
    }
}
