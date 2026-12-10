/// No-op `ActivationControlling` for SwiftUI previews.
struct PreviewActivation: ActivationControlling {
    func setShowsInDock(_ showsInDock: Bool) {}
    func activate() {}
    func terminate() {}
    func relaunch() {}
    func setAppearance(_ mode: AppearanceMode) {}
}
