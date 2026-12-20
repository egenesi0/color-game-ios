// GameTests.swift
// Timer, scoring and game over behave like js/script.js.

import Testing
@testable import ColorEngine

@Suite struct GameTests {
    @Test func startsAtLevel1With60Seconds() {
        var rng = SeededGenerator(seed: 3)
        let game = Game(using: &rng)
        #expect(game.phase == .playing)
        #expect(game.score == 0)
        #expect(game.level == 1)
        #expect(game.timeLeft == 60)
        #expect(game.board.size == 2)
        #expect(game.maxGridSize == 2)
    }

    @Test func rightTapScoresAndAddsASecondUpTo60() {
        var rng = SeededGenerator(seed: 3)
        var game = Game(using: &rng)
        #expect(game.tap(game.board.oddIndex, using: &rng) == .correct)
        #expect(game.score == 1)
        #expect(game.level == 2)
        #expect(game.timeLeft == 60)
        #expect(game.board.size == 4)
        #expect(game.maxGridSize == 4)

        for _ in 0..<5 { _ = game.tick() }
        #expect(game.timeLeft == 55)
        _ = game.tap(game.board.oddIndex, using: &rng)
        #expect(game.timeLeft == 56)
    }

    @Test func wrongTapEndsTheGame() {
        var rng = SeededGenerator(seed: 5)
        var game = Game(using: &rng)
        let wrong = (game.board.oddIndex + 1) % game.board.tileCount
        #expect(game.tap(wrong, using: &rng) == .wrong)
        #expect(game.phase == .over(.wrongTile))
        #expect(game.tappedIndex == wrong)
        #expect(game.tap(game.board.oddIndex, using: &rng) == .ignored)
        #expect(game.tick() == .ignored)
    }

    @Test func timeRunsOut() {
        var rng = SeededGenerator(seed: 7)
        var game = Game(using: &rng)
        var results: [Game.TickResult] = []
        for _ in 0..<60 { results.append(game.tick()) }
        #expect(results[0] == .tick)
        #expect(results[49] == .low(10))
        #expect(results[58] == .low(1))
        #expect(results[59] == .timeUp)
        #expect(game.phase == .over(.time))
        #expect(game.timeLeft == 0)
        #expect(game.tappedIndex == nil)
    }

    @Test func gridTopsOutAt8() {
        var rng = SeededGenerator(seed: 9)
        var game = Game(using: &rng)
        for _ in 0..<30 { _ = game.tap(game.board.oddIndex, using: &rng) }
        #expect(game.score == 30)
        #expect(game.board.size == 8)
        #expect(game.maxGridSize == 8)
    }
}
