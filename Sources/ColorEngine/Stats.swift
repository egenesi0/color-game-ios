// Stats.swift
// What the home screen shows: best score, games played, average score.

public struct Stats: Codable, Equatable, Sendable {
    public var best: Int
    public var played: Int
    public var totalScore: Int

    public init(best: Int = 0, played: Int = 0, totalScore: Int = 0) {
        self.best = best
        self.played = played
        self.totalScore = totalScore
    }

    /// Average score, rounded; 0 before the first game.
    public var average: Int {
        played == 0 ? 0 : Int((Double(totalScore) / Double(played)).rounded())
    }

    /// Adds a finished game. Returns the best score before it.
    @discardableResult
    public mutating func record(score: Int) -> (previousBest: Int, isNewBest: Bool) {
        let previous = best
        played += 1
        totalScore += score
        if score > best { best = score }
        return (previous, score > previous)
    }
}
