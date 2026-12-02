/// Plays the short lock and unlock sounds; behind a protocol so tests can check what played.
protocol SoundPlaying {
    func play(_ cue: SoundCue)
}
