// BoardTests.swift
// Boards follow the web game's rules (js/script.js generateLevel).

import Testing
@testable import ColorEngine

@Suite struct BoardTests {
    @Test func gridSizesStepEveryTwoLevels() {
        let sizes = (1...10).map { Board.gridSize(level: $0) }
        #expect(sizes == [2, 4, 4, 6, 6, 8, 8, 8, 8, 8])
    }

    @Test func colorGapShrinksFromLevel11AndStopsAt10() {
        #expect(Board.colorDelta(level: 1) == 40)
        #expect(Board.colorDelta(level: 10) == 40)
        #expect(Board.colorDelta(level: 11) == 39)
        #expect(Board.colorDelta(level: 40) == 10)
        #expect(Board.colorDelta(level: 200) == 10)
    }

    @Test func boardsArePastelWithOneLighterTile() {
        var rng = SeededGenerator(seed: 1)
        for level in 1...60 {
            let board = Board.generate(level: level, using: &rng)
            #expect(board.size == Board.gridSize(level: level))
            #expect((0..<board.tileCount).contains(board.oddIndex))
            for c in [board.base.r, board.base.g, board.base.b] { #expect((127...254).contains(c)) }
            #expect(board.odd == board.base.lighter(by: Board.colorDelta(level: level)))
            #expect(board.odd != board.base)
            #expect(board.color(at: board.oddIndex) == board.odd)
            #expect(board.color(at: (board.oddIndex + 1) % board.tileCount) == board.base)
        }
    }

    @Test func lighterClipsAt255() {
        #expect(RGB(250, 200, 127).lighter(by: 40) == RGB(255, 240, 167))
    }

    @Test func sameSeedSameBoards() {
        var a = SeededGenerator(seed: 42)
        var b = SeededGenerator(seed: 42)
        for level in 1...20 {
            #expect(Board.generate(level: level, using: &a) == Board.generate(level: level, using: &b))
        }
    }
}
