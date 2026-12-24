import AVFoundation
import ColorEngine

/// Plays the game's synthesised sounds (Tones.swift). Off in Settings › Sounds, and with the
/// phone's silent switch; music from other apps keeps playing.
@MainActor
final class Sounds {
    static let shared = Sounds()

    private var players: [Sound: AVAudioPlayer] = [:]

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for sound in Sound.allCases {
            players[sound] = try? AVAudioPlayer(data: sound.wav())
        }
    }

    private var enabled: Bool {
        !Launch.isScreenshot && UserDefaults.standard.object(forKey: Settings.soundsKey) as? Bool ?? true
    }

    /// Gets the audio hardware ready, so the first tap's sound isn't late.
    func prepare() {
        guard enabled else { return }
        players.values.forEach { $0.prepareToPlay() }
    }

    func play(_ sound: Sound) {
        guard enabled, let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }
}
