import Foundation

/// Where macOS lists the permission KeyBrush needs. Its name, and the steps to grant it,
/// change between macOS versions, so the setup text and the Settings link follow this.
enum PermissionPage: Equatable {
    /// macOS 15.6–26: Privacy & Security › Accessibility.
    case accessibility
    /// macOS 27.0–27.2: Privacy & Security › Device Control and Data Access.
    case deviceControl
    /// macOS 27.3 and later: Privacy & Security › System & App Protection Override.
    /// KeyBrush needs "Override System Protections"; "Choose Apps" only covers chosen apps.
    case protectionOverride

    init(version: OperatingSystemVersion) {
        switch (version.majorVersion, version.minorVersion) {
        case (28..., _), (27, 3...): self = .protectionOverride
        case (27, _): self = .deviceControl
        default: self = .accessibility
        }
    }

    /// The page on the Mac this runs on.
    static var current: PermissionPage {
        PermissionPage(version: ProcessInfo.processInfo.operatingSystemVersion)
    }
}
