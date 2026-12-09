import AppKit

/// `TouchBarLocking` with the private "system modal" Touch Bar, the same call Pock and MTMR use
/// to fill the whole bar. Apple has no public API for this: an app's own `NSTouchBar` only
/// fills the app area, and the Control Strip stays live.
///
/// Every private symbol is looked up at runtime. If one is missing (a future macOS),
/// `isAvailable` is `false` and `lock()` does nothing, so the app never crashes over it.
final class SystemModalTouchBar: TouchBarLocking {
    private typealias PresentWithPlacement = @convention(c) (AnyObject, Selector, NSTouchBar, Int64, NSString) -> Void
    private typealias Dismiss = @convention(c) (AnyObject, Selector, NSTouchBar) -> Void
    private typealias ShowsCloseBox = @convention(c) (Bool) -> Void

    private static let presentSelector = NSSelectorFromString("presentSystemModalTouchBar:placement:systemTrayItemIdentifier:")
    private static let dismissSelector = NSSelectorFromString("dismissSystemModalTouchBar:")
    /// Placement 1 covers the full width, Control Strip included.
    private static let fullWidthPlacement: Int64 = 1
    private static let trayIdentifier = "dev.oemurlu.KeyBrush.lock" as NSString

    private let present: PresentWithPlacement?
    private let dismiss: Dismiss?
    private let showsCloseBox: ShowsCloseBox?
    private var shownBar: NSTouchBar?

    init() {
        let meta: AnyClass? = object_getClass(NSTouchBar.self)
        present = Self.classMethod(meta, Self.presentSelector, as: PresentWithPlacement.self)
        dismiss = Self.classMethod(meta, Self.dismissSelector, as: Dismiss.self)

        let handle = dlopen("/System/Library/PrivateFrameworks/DFRFoundation.framework/DFRFoundation", RTLD_LAZY)
        showsCloseBox = handle
            .flatMap { dlsym($0, "DFRSystemModalShowsCloseBoxWhenFrontMost") }
            .map { unsafeBitCast($0, to: ShowsCloseBox.self) }
    }

    var isAvailable: Bool {
        present != nil && dismiss != nil
    }

    var isLocked: Bool {
        shownBar != nil
    }

    func lock() {
        // Never show a bar we couldn't take down again.
        guard shownBar == nil, isAvailable, let present else { return }
        // Without this the system draws an ✕ that closes our bar.
        showsCloseBox?(false)
        let bar = NSTouchBar()
        present(NSTouchBar.self, Self.presentSelector, bar, Self.fullWidthPlacement, Self.trayIdentifier)
        shownBar = bar
    }

    func unlock() {
        guard let bar = shownBar else { return }
        dismiss?(NSTouchBar.self, Self.dismissSelector, bar)
        shownBar = nil
    }

    private static func classMethod<T>(_ meta: AnyClass?, _ selector: Selector, as type: T.Type) -> T? {
        guard let meta, let method = class_getInstanceMethod(meta, selector) else { return nil }
        return unsafeBitCast(method_getImplementation(method), to: type)
    }
}
