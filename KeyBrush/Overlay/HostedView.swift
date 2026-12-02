import AppKit
import SwiftUI

/// Shows an existing AppKit view inside SwiftUI (used for the inline Touch ID prompt,
/// which must be created before SwiftUI lays out the lock screen).
///
/// The view keeps its own size (it may have fixed-size constraints) and is centered
/// in a container, so it sits inside the SwiftUI frame instead of at its own origin.
struct HostedView: NSViewRepresentable {
    let view: NSView

    func makeNSView(context: Context) -> NSView {
        let container = NSView()
        view.removeFromSuperview()
        view.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(view)
        NSLayoutConstraint.activate([
            view.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            view.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        ])
        return container
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
