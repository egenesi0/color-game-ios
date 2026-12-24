import ColorEngine
import Foundation
import Observation

/// What a finished game shows on the game over screen.
struct GameSummary: Equatable {
    let reason: Game.EndReason
    let score: Int
    let level: Int
    let maxGridSize: Int
    let previousBest: Int
    let isNewBest: Bool
    /// The last board, with the wrong tile if a tap ended the game.
    let board: Board
    let tappedIndex: Int?
}

/// Which screen is up, the running game and the saved stats.
@MainActor
@Observable
final class AppModel {
    enum Screen: Equatable {
        case home
        case play
        case over
    }

    var screen: Screen = .home
    var showSettings = false
    private(set) var session: PlaySession?
    private(set) var summary: GameSummary?
    private(set) var stats: Stats

    private let defaults: UserDefaults
    private static let statsKey = "stats"

    init(defaults: UserDefaults? = nil) {
        let d = defaults ?? (Launch.isScreenshot ? Launch.screenshotDefaults : .standard)
        self.defaults = d
        stats = d.data(forKey: Self.statsKey).flatMap { try? JSONDecoder().decode(Stats.self, from: $0) } ?? Stats()
    }

    func startGame(seed: UInt64? = nil) {
        session?.stop()
        let s = PlaySession(seed: seed) { [weak self] game in self?.finish(game) }
        session = s
        summary = nil
        screen = .play
        s.start()
        Sounds.shared.prepare()
    }

    /// Leaves a running game without counting it.
    func quit() {
        session?.stop()
        session = nil
        screen = .home
    }

    func goHome() {
        session = nil
        screen = .home
    }

    private func finish(_ game: Game) {
        guard case let .over(reason) = game.phase else { return }
        let result = stats.record(score: game.score)
        save()
        summary = GameSummary(reason: reason, score: game.score, level: game.level, maxGridSize: game.maxGridSize,
                              previousBest: result.previousBest, isNewBest: result.isNewBest,
                              board: game.board, tappedIndex: game.tappedIndex)
        Haptics.gameOver()
        if reason == .wrongTile {
            Sounds.shared.play(.wrong)
        } else if !result.isNewBest {
            Sounds.shared.play(.timeUp)
        }
        guard !Launch.isScreenshot else {
            screen = .over
            return
        }
        // The game is already saved; leave the board up a moment to show the odd tile.
        let finished = session
        Task {
            try? await Task.sleep(for: .milliseconds(900))
            guard session === finished, screen == .play else { return }
            screen = .over
            if result.isNewBest {
                Haptics.newBest()
                Sounds.shared.play(.newBest)
            }
        }
    }

    private func save() {
        if let data = try? JSONEncoder().encode(stats) { defaults.set(data, forKey: Self.statsKey) }
    }

    /// Fake stats for screenshots.
    func demoStats() {
        stats = Stats(best: 27, played: 41, totalScore: 742)
    }
}
