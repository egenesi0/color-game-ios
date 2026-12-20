// RGB.swift
// An sRGB colour with 0...255 channels, as the web game builds them.

public struct RGB: Hashable, Codable, Sendable, CustomStringConvertible {
    public var r: Int
    public var g: Int
    public var b: Int

    public init(_ r: Int, _ g: Int, _ b: Int) {
        self.r = r
        self.g = g
        self.b = b
    }

    /// Each channel raised by `delta`, clipped at 255 (js/script.js: `Math.min(base + colorDelta, 255)`).
    public func lighter(by delta: Int) -> RGB {
        RGB(min(r + delta, 255), min(g + delta, 255), min(b + delta, 255))
    }

    public var description: String { "rgb(\(r), \(g), \(b))" }
}
