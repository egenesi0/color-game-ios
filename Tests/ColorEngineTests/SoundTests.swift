// SoundTests.swift

import Foundation
import Testing
@testable import ColorEngine

@Suite struct SoundTests {
    @Test(arguments: Sound.allCases)
    func isShortAudibleAndNotClipped(_ sound: Sound) {
        let samples = sound.samples()
        #expect(samples.count > 2_000 && samples.count < 44_100)
        let peak = samples.map { abs(Int($0)) }.max() ?? 0
        #expect(peak > 1_000 && peak < 32_000)
        // starts and ends in silence, so it doesn't click
        #expect(abs(Int(samples[0])) < 50)
        #expect(abs(Int(samples[samples.count - 1])) < 50)
    }

    @Test func wavHeaderMatchesTheSamples() {
        let wav = Sound.correct.wav()
        let bytes = Sound.correct.samples().count * 2
        #expect(wav.count == 44 + bytes)
        #expect(wav.prefix(4) == Data("RIFF".utf8))
        var dataSize = 0
        for i in 0..<4 { dataSize |= Int(wav[40 + i]) << (8 * i) }
        #expect(dataSize == bytes)
    }
}
