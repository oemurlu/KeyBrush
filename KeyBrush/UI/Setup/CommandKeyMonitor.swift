import AppKit

/// Reports Left ⌘ / Right ⌘ while the setup window is in front, for the unlock practice.
/// Uses a local event monitor, so it needs no permission and sees only KeyBrush's own events.
final class CommandKeyMonitor {
    private var monitor: Any?

    func start(onChange: @escaping (_ left: Bool, _ right: Bool) -> Void) {
        stop()
        monitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { event in
            let raw = UInt64(event.modifierFlags.rawValue)
            onChange(
                raw & EventClassifier.leftCommandMask != 0,
                raw & EventClassifier.rightCommandMask != 0
            )
            return event
        }
    }

    func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
    }
}
