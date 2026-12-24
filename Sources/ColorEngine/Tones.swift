// Tones.swift
// The game's sounds, synthesised as short WAV files (no audio assets).
// Port of native/sounds.js in color-game-mobile.

import Foundation

public enum Sound: String, CaseIterable, Sendable {
    case correct
    case wrong
    case tick
    /// The last three seconds.
    case lastTick
    case timeUp
    case newBest

    var tones: [Tone] {
        switch self {
        case .correct:
            [Tone(880, length: 0.09, volume: 0.08), Tone(1320, at: 0.04, length: 0.1, volume: 0.05)]
        case .wrong:
            [Tone(196, length: 0.22, volume: 0.14, wave: .triangle),
             Tone(147, at: 0.08, length: 0.28, volume: 0.12, wave: .triangle)]
        case .tick:
            [Tone(660, length: 0.05, volume: 0.06, wave: .square)]
        case .lastTick:
            [Tone(990, length: 0.05, volume: 0.06, wave: .square)]
        case .timeUp:
            [Tone(523, length: 0.18, volume: 0.1), Tone(392, at: 0.16, length: 0.18, volume: 0.1),
             Tone(262, at: 0.32, length: 0.35, volume: 0.1)]
        case .newBest:
            [523.0, 659, 784, 1047].enumerated().map { i, frequency in
                Tone(frequency, at: Double(i) * 0.09, length: 0.22, volume: 0.09)
            }
        }
    }

    /// Mono 16-bit samples at `sampleRate`.
    public func samples(sampleRate: Int = 44_100) -> [Int16] {
        let tones = tones
        let length = tones.map { $0.start + $0.length }.max() ?? 0
        return (0..<Int(length * Double(sampleRate))).map { i in
            let t = Double(i) / Double(sampleRate)
            // The web volumes are quiet next to other iPhone apps.
            let v = 2 * tones.reduce(0) { $0 + $1.value(at: t) }
            return Int16(max(-1, min(1, v)) * Double(Int16.max))
        }
    }

    /// A complete WAV file.
    public func wav(sampleRate: Int = 44_100) -> Data {
        let pcm = samples(sampleRate: sampleRate)
        var data = Data()
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        let byteCount = UInt32(pcm.count * 2)
        data.append(contentsOf: "RIFF".utf8)
        append(36 + byteCount)
        data.append(contentsOf: "WAVEfmt ".utf8)
        append(UInt32(16))
        append(UInt16(1)) // PCM
        append(UInt16(1)) // mono
        append(UInt32(sampleRate))
        append(UInt32(sampleRate * 2))
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: "data".utf8)
        append(byteCount)
        for sample in pcm { append(sample) }
        return data
    }
}

/// One soft tone: a quick attack, then an exponential fade.
struct Tone {
    enum Wave {
        case sine
        case triangle
        case square
    }

    let frequency: Double
    let start: Double
    let length: Double
    let volume: Double
    let wave: Wave

    init(_ frequency: Double, at start: Double = 0, length: Double, volume: Double, wave: Wave = .sine) {
        self.frequency = frequency
        self.start = start
        self.length = length
        self.volume = volume
        self.wave = wave
    }

    func value(at time: Double) -> Double {
        let t = time - start
        guard t >= 0, t < length else { return 0 }
        let attack = 0.01
        let silence = 0.0001
        let gain = t < attack
            ? silence * pow(volume / silence, t / attack)
            : volume * pow(silence / volume, (t - attack) / (length - attack))
        let s = sin(2 * .pi * frequency * t)
        switch wave {
        case .sine: return gain * s
        case .triangle: return gain * 2 / .pi * asin(s)
        case .square: return gain * (s >= 0 ? 1 : -1)
        }
    }
}
