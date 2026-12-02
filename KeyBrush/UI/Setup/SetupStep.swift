import Foundation

/// Steps of the first-launch setup flow (approved design A).
nonisolated enum SetupStep: Int, CaseIterable, Sendable {
    case welcome
    case permission
    case practice
    case done
}
