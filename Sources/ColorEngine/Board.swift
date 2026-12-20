// Board.swift
// One board: a square grid of tiles in a base colour with one slightly lighter tile.
// Same rules as generateLevel in the web game (js/script.js).

public struct Board: Hashable, Codable, Sendable {
    /// Tiles per side: 2, 4, 6 or 8.
    public let size: Int
    public let base: RGB
    public let odd: RGB
    /// Index of the odd tile, row by row from the top left.
    public let oddIndex: Int
    /// The level the board was made for (the colour gap depends on it).
    public let level: Int

    public init(size: Int, base: RGB, odd: RGB, oddIndex: Int, level: Int) {
        self.size = size
        self.base = base
        self.odd = odd
        self.oddIndex = oddIndex
        self.level = level
    }

    public var tileCount: Int { size * size }

    /// How much lighter the odd tile is, per channel, before clipping at 255.
    public var delta: Int { Board.colorDelta(level: level) }

    public func color(at index: Int) -> RGB { index == oddIndex ? odd : base }

    /// Grid sizes step up every two levels: 2×2 (level 1), 4×4 (2–3), 6×6 (4–5), then 8×8.
    public static func gridSize(level: Int) -> Int {
        let sizes = [2, 4, 6, 8]
        return sizes[min(max(level, 0) / 2, sizes.count - 1)]
    }

    /// The odd tile's gap: 40 points until level 10, one less per level after that, never under 10.
    public static func colorDelta(level: Int) -> Int {
        max(10, min(40, 50 - level))
    }

    /// A random pastel: every channel in 127...254.
    public static func randomPastel<G: RandomNumberGenerator>(using rng: inout G) -> RGB {
        RGB(Int.random(in: 127...254, using: &rng),
            Int.random(in: 127...254, using: &rng),
            Int.random(in: 127...254, using: &rng))
    }

    public static func generate<G: RandomNumberGenerator>(level: Int, using rng: inout G) -> Board {
        let size = gridSize(level: level)
        let base = randomPastel(using: &rng)
        return Board(size: size, base: base, odd: base.lighter(by: colorDelta(level: level)),
                     oddIndex: Int.random(in: 0..<(size * size), using: &rng), level: level)
    }
}
