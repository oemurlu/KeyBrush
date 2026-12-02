import AppKit
import SwiftUI

/// Shows an existing AppKit view inside SwiftUI (used for the inline Touch ID prompt,
/// which must be created before SwiftUI lays out the lock screen).
struct HostedView: NSViewRepresentable {
    let view: NSView

    func makeNSView(context: Context) -> NSView {
        view
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
