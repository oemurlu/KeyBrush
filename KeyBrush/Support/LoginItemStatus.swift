/// Whether KeyBrush opens at login, as the system sees it.
nonisolated enum LoginItemStatus: Equatable, Sendable {
    case enabled
    case disabled
    /// Registered, but the user still has to allow it in System Settings › Login Items.
    case needsApproval
}
