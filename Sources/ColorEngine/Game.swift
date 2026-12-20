// Game.swift
// One game: 60 seconds, +1 second per right tap (up to 60), a wrong tap ends it.
// Same rules as js/script.js in the web game. The app drives the clock by calling tick() once a second.

public struct Game: Sendable {
    public static let maxTime = 60
    /// From here down the timer turns red and each tick gives a haptic.
    public static let lowTime = 10

    public enum EndReason: String, Sendable, Codable {
        case time
        case wrongTile
    }

    public enum Phase: Equatable, Sendable {
        case playing
        case over(EndReason)
    }

    public enum TapResult: Equatable, Sendable {
        case correct
        case wrong
        /// The game is already over.
        case ignored
    }

    public enum TickResult: Equatable, Sendable {
        case tick
        /// A tick with this many seconds left, at or under lowTime.
        case low(Int)
        case timeUp
        case ignored
    }

    public private(set) var phase: Phase = .playing
    /// Right taps so far.
    public private(set) var score = 0
    /// The level of the board on screen (starts at 1, +1 per right tap).
    public private(set) var level = 1
    public private(set) var timeLeft = Game.maxTime
    public private(set) var board: Board
    /// The biggest grid this game reached.
    public private(set) var maxGridSize: Int
    /// The wrong tile that ended the game, if a tap ended it.
    public private(set) var tappedIndex: Int?

    public init<G: RandomNumberGenerator>(using rng: inout G) {
        board = Board.generate(level: 1, using: &rng)
        maxGridSize = board.size
    }

    public init() {
        var rng = SystemRandomNumberGenerator()
        self.init(using: &rng)
    }

    public var isOver: Bool { phase != .playing }

    public mutating func tap<G: RandomNumberGenerator>(_ index: Int, using rng: inout G) -> TapResult {
        guard phase == .playing else { return .ignored }
        guard index == board.oddIndex else {
            tappedIndex = index
            phase = .over(.wrongTile)
            return .wrong
        }
        score += 1
        level += 1
        timeLeft = min(timeLeft + 1, Game.maxTime)
        board = Board.generate(level: level, using: &rng)
        maxGridSize = max(maxGridSize, board.size)
        return .correct
    }

    public mutating func tap(_ index: Int) -> TapResult {
        var rng = SystemRandomNumberGenerator()
        return tap(index, using: &rng)
    }

    /// One second has passed.
    public mutating func tick() -> TickResult {
        guard phase == .playing else { return .ignored }
        timeLeft -= 1
        if timeLeft <= 0 {
            timeLeft = 0
            phase = .over(.time)
            return .timeUp
        }
        return timeLeft <= Game.lowTime ? .low(timeLeft) : .tick
    }
}
