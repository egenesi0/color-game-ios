import ColorEngine
import Foundation
import Observation

/// A game in progress and its clock. The clock ticks once a second; pausing keeps the part of
/// the second already gone, so pausing never gains or loses time (as in the web game).
@MainActor
@Observable
final class PlaySession {
    private(set) var game: Game
    private(set) var isPaused = false

    private var rng: AnyGenerator
    private let onFinish: @MainActor (Game) -> Void
    private var clock: Task<Void, Never>?
    /// When the current second started, to know how much of it is left after a pause.
    private var secondStart = ContinuousClock.now
    private var elapsedInSecond: Duration = .zero

    init(seed: UInt64?, onFinish: @escaping @MainActor (Game) -> Void) {
        var rng = seed.map { AnyGenerator(SeededGenerator(seed: $0)) } ?? AnyGenerator(SystemRandomNumberGenerator())
        game = Game(using: &rng)
        self.rng = rng
        self.onFinish = onFinish
    }

    var isLowOnTime: Bool { game.timeLeft <= Game.lowTime }

    func start() {
        runClock(firstTickIn: .seconds(1))
    }

    func stop() {
        clock?.cancel()
        clock = nil
    }

    /// `turn` is the score when the tapped board was drawn: a late tap on the board before never
    /// counts against the new one.
    func tap(_ index: Int, turn: Int) {
        guard !isPaused, turn == game.score else { return }
        switch game.tap(index, using: &rng) {
        case .correct:
            Haptics.correct()
            Sounds.shared.play(.correct)
        case .wrong: end()
        case .ignored: break
        }
    }

    func pause() {
        guard !isPaused, !game.isOver else { return }
        elapsedInSecond = min(ContinuousClock.now - secondStart, .milliseconds(999))
        stop()
        isPaused = true
    }

    func resume() {
        guard isPaused else { return }
        isPaused = false
        runClock(firstTickIn: .seconds(1) - elapsedInSecond)
    }

    private func runClock(firstTickIn: Duration) {
        stop()
        secondStart = ContinuousClock.now - (.seconds(1) - firstTickIn)
        clock = Task { [weak self] in
            var next = ContinuousClock.now + firstTickIn
            while !Task.isCancelled {
                try? await Task.sleep(until: next, clock: .continuous)
                guard !Task.isCancelled, let self else { return }
                self.secondStart = next
                self.tick()
                if self.game.isOver { return }
                next += .seconds(1)
            }
        }
    }

    private func tick() {
        switch game.tick() {
        case let .low(seconds):
            Haptics.tick()
            Sounds.shared.play(seconds <= 3 ? .lastTick : .tick)
        case .timeUp: end()
        case .tick, .ignored: break
        }
    }

    private func end() {
        stop()
        onFinish(game)
    }

    // MARK: Screenshots

    /// Plays `moves` right taps without haptics, and stops the clock so the picture is steady.
    func demoPlay(_ moves: Int, timeLeft: Int) {
        stop()
        for _ in 0..<moves { _ = game.tap(game.board.oddIndex, using: &rng) }
        while game.timeLeft > timeLeft, !game.isOver { _ = game.tick() }
    }

    func demoWrongTap() {
        let wrong = (game.board.oddIndex + game.board.size + 1) % game.board.tileCount
        _ = game.tap(wrong, using: &rng)
        end()
    }
}

/// Type-erased generator, so a session can use either a seeded or the system generator.
struct AnyGenerator: RandomNumberGenerator {
    private var nextValue: () -> UInt64

    init<G: RandomNumberGenerator>(_ generator: G) {
        var g = generator
        nextValue = { g.next() }
    }

    mutating func next() -> UInt64 { nextValue() }
}
