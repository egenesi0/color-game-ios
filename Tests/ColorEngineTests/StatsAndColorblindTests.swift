// StatsAndColorblindTests.swift

import Testing
@testable import ColorEngine

@Suite struct StatsTests {
    @Test func recordsBestPlayedAndAverage() {
        var stats = Stats()
        #expect(stats.average == 0)
        let first = stats.record(score: 10)
        #expect(first.previousBest == 0 && first.isNewBest)
        let second = stats.record(score: 5)
        #expect(second.previousBest == 10 && !second.isNewBest)
        let tie = stats.record(score: 10)
        #expect(tie.previousBest == 10 && !tie.isNewBest)
        #expect(stats.best == 10)
        #expect(stats.played == 3)
        #expect(stats.average == 8)
    }
}

@Suite struct ColorblindTests {
    @Test func pairDiffersOnlyInLightness() {
        var rng = SeededGenerator(seed: 11)
        for level in [1, 10, 25, 40, 80] {
            for _ in 0..<50 {
                let board = Colorblind.recolored(Board.generate(level: level, using: &rng))
                let lo = OKLab(board.base), hi = OKLab(board.odd)
                // lighter by about the game's gap (rounding to 0...255 moves it a little)
                let dL = hi.L - lo.L
                #expect(abs(dL - Double(Board.colorDelta(level: level)) * Colorblind.lightnessPerPoint) < 0.01)
                // same hue and chroma, within rounding
                #expect(abs(hi.a - lo.a) < 0.01)
                #expect(abs(hi.b - lo.b) < 0.01)
            }
        }
    }

    @Test func keepsTheOddTileIndex() {
        var rng = SeededGenerator(seed: 12)
        let board = Board.generate(level: 5, using: &rng)
        #expect(Colorblind.recolored(board).oddIndex == board.oddIndex)
    }
}
