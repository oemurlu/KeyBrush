import Foundation

nonisolated enum InputBlockingError: Error, Equatable, Sendable {
    /// `start` was called while blocking is already running.
    case alreadyRunning
    /// `CGEvent.tapCreate` returned nil — usually the permission is missing.
    case tapCreationFailed
}
