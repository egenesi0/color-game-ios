// Colorblind.swift
// Colorblind mode: the odd tile differs only in lightness, never in hue.
// Port of native/colorblind.js in color-game-mobile.
//
// The game makes the odd tile lighter by adding the same amount to R, G and B. Channels near
// 255 clip, so on many boards the odd tile ends up differing in only one or two channels: a
// change of hue that colour-blind players may not see. Here both colours share hue and chroma
// and differ only in OKLab lightness, keeping the game's difficulty curve.

import Foundation

public enum Colorblind {
    /// About 0.003 of OKLab lightness per point of the game's gap matches what that gap looks
    /// like on unclipped pastels.
    static let lightnessPerPoint = 0.003

    /// A base / odd pair for `base` that differs only in lightness.
    public static func pair(base: RGB, level: Int) -> (base: RGB, odd: RGB) {
        let dL = Double(Board.colorDelta(level: level)) * lightnessPerPoint
        let lab = OKLab(base)
        // keep the tiles light (as in the game) with room for the odd one above
        let L = max(0.6, min(lab.L, 0.97 - dL))
        // same hue; reduce chroma only as far as needed to fit both in sRGB
        for i in stride(from: 20, through: 0, by: -1) {
            let k = Double(i) / 20
            let lo = OKLab(L: L, a: lab.a * k, b: lab.b * k).linear
            let hi = OKLab(L: L + dL, a: lab.a * k, b: lab.b * k).linear
            if inGamut(lo) && inGamut(hi) { return (srgb(lo), srgb(hi)) }
        }
        return (srgb(OKLab(L: L, a: 0, b: 0).linear), srgb(OKLab(L: L + dL, a: 0, b: 0).linear))
    }

    /// The board as colorblind mode shows it.
    public static func recolored(_ board: Board) -> Board {
        let p = pair(base: board.base, level: board.level)
        return Board(size: board.size, base: p.base, odd: p.odd, oddIndex: board.oddIndex, level: board.level)
    }

    static func inGamut(_ c: [Double]) -> Bool {
        c.allSatisfy { $0 >= -1e-4 && $0 <= 1 + 1e-4 }
    }

    static func srgb(_ c: [Double]) -> RGB {
        func channel(_ v: Double) -> Int {
            let x = max(0, min(1, v))
            return Int((255 * (x <= 0.0031308 ? 12.92 * x : 1.055 * pow(x, 1 / 2.4) - 0.055)).rounded())
        }
        return RGB(channel(c[0]), channel(c[1]), channel(c[2]))
    }
}

/// OKLab (Björn Ottosson's reference matrices).
struct OKLab {
    var L: Double
    var a: Double
    var b: Double

    init(L: Double, a: Double, b: Double) {
        self.L = L
        self.a = a
        self.b = b
    }

    init(_ rgb: RGB) {
        func linear(_ c: Int) -> Double {
            let x = Double(c) / 255
            return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
        }
        let r = linear(rgb.r), g = linear(rgb.g), bl = linear(rgb.b)
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * bl)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * bl)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * bl)
        L = 0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s
        a = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s
        b = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s
    }

    /// Linear sRGB; may be outside 0...1 when out of gamut.
    var linear: [Double] {
        var l = L + 0.3963377774 * a + 0.2158037573 * b
        var m = L - 0.1055613458 * a - 0.0638541728 * b
        var s = L - 0.0894841775 * a - 1.291485548 * b
        l = l * l * l
        m = m * m * m
        s = s * s * s
        return [
            4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
        ]
    }
}
