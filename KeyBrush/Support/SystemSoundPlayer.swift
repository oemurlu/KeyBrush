import AppKit

/// Uses the built-in macOS sounds, so KeyBrush ships no audio files.
struct SystemSoundPlayer: SoundPlaying {
    func play(_ cue: SoundCue) {
        let name: NSSound.Name = switch cue {
        case .lock: "Tink"
        case .unlock: "Glass"
        }
        NSSound(named: name)?.play()
    }
}
