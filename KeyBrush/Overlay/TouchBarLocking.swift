/// Takes over the whole Touch Bar during a lock, including the Control Strip
/// (brightness, volume, Siri). Touches on the Touch Bar never reach the event tap,
/// so this is the only way to lock it.
protocol TouchBarLocking: AnyObject {
    /// The system calls this needs were found. On Macs without a Touch Bar they still exist and do nothing.
    var isAvailable: Bool { get }
    /// Covers the whole Touch Bar with an empty bar. Safe to call more than once.
    func lock()
    /// Gives the normal Touch Bar back. Safe to call more than once.
    func unlock()
}
