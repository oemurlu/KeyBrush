import Testing

/// Parent suite for tests that touch the real system (event taps, hotkeys, presentation options).
/// They share global state, so they must never run in parallel with each other.
@Suite(.serialized)
enum RealMacTests {}
