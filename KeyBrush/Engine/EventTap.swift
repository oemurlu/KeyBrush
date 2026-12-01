import CoreGraphics
import Foundation
import os

/// Active HID-level event tap on its own thread (see `docs` Phase 0 findings in the workspace).
///
/// - Drops events that the `LockPolicy` blocks.
/// - Feeds button and ⌘ changes to the `UnlockDetector`.
/// - Turns itself back on when the system disables it.
///
/// `@unchecked Sendable`: all mutable state lives in `state`, guarded by an unfair lock.
nonisolated final class EventTap: InputBlocking, @unchecked Sendable {
    private struct State {
        var policy = LockPolicy.full
        var detector = UnlockDetector()
        var tap: CFMachPort?
        var runLoop: CFRunLoop?
        var isRunning = false
        /// Bumped on every start, so a tap thread from an earlier start knows to exit.
        var generation = 0
        var seenEvents = 0
        var blockedEvents = 0
        var reenableCount = 0
    }

    private let state = OSAllocatedUnfairLock(uncheckedState: State())
    private let sourceProcessID: pid_t?
    private let logger = Logger(subsystem: "KeyBrush", category: "EventTap")

    /// - Parameter sourceProcessID: if set, only events posted by this process are handled
    ///   and everything else passes through. Used by the self-test so real input is not touched.
    init(sourceProcessID: pid_t? = nil) {
        self.sourceProcessID = sourceProcessID
    }

    // MARK: InputBlocking

    func start(policy: LockPolicy, detector: UnlockDetector) throws(InputBlockingError) {
        let generation = state.withLockUnchecked { state -> Int? in
            if state.isRunning { return nil }
            state = State(policy: policy, detector: detector, isRunning: true, generation: state.generation + 1)
            return state.generation
        }
        guard let generation else { throw .alreadyRunning }

        // Retained for the tap thread's lifetime; released when the thread ends.
        let refcon = Unmanaged.passRetained(self)
        guard let tap = CGEvent.tapCreate(
            tap: .cghidEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask.max,
            callback: { _, type, event, refcon in
                guard let refcon else { return Unmanaged.passUnretained(event) }
                return Unmanaged<EventTap>.fromOpaque(refcon).takeUnretainedValue().handle(type: type, event: event)
            },
            userInfo: refcon.toOpaque()
        ) else {
            refcon.release()
            state.withLockUnchecked { $0.isRunning = false }
            logger.error("tapCreate failed")
            throw .tapCreationFailed
        }
        state.withLockUnchecked { $0.tap = tap }

        let ready = DispatchSemaphore(value: 0)
        let thread = Thread { [self] in
            runTapLoop(generation: generation, ready: ready)
            refcon.release()
        }
        thread.name = "KeyBrush.EventTap"
        thread.qualityOfService = .userInteractive
        thread.start()
        ready.wait()
        logger.info("tap started")
    }

    func stop() {
        let (tap, runLoop) = state.withLockUnchecked { state -> (CFMachPort?, CFRunLoop?) in
            let result = (state.tap, state.runLoop)
            state.isRunning = false
            state.tap = nil
            state.runLoop = nil
            state.detector.reset()
            return result
        }
        guard let tap else { return }
        CGEvent.tapEnable(tap: tap, enable: false)
        if let runLoop { CFRunLoopStop(runLoop) }
        logger.info("tap stopped")
    }

    func status() -> InputBlockingStatus {
        let now = ProcessInfo.processInfo.systemUptime
        return state.withLockUnchecked { state in
            InputBlockingStatus(
                isRunning: state.isRunning,
                unlockProgress: state.detector.progress(at: now),
                isUnlockRequested: state.detector.isUnlockRequested(at: now),
                seenEvents: state.seenEvents,
                blockedEvents: state.blockedEvents,
                reenableCount: state.reenableCount
            )
        }
    }

    // MARK: Tap thread

    private func runTapLoop(generation: Int, ready: DispatchSemaphore) {
        guard let tap = state.withLockUnchecked({ $0.tap }) else {
            ready.signal()
            return
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        let runLoop = CFRunLoopGetCurrent()
        CFRunLoopAddSource(runLoop, source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        state.withLockUnchecked { $0.runLoop = runLoop }
        ready.signal()

        // Short slices instead of CFRunLoopRun(), so a stop that lands before the loop starts is not lost.
        while state.withLockUnchecked({ $0.isRunning && $0.generation == generation }) {
            CFRunLoopRunInMode(.defaultMode, 0.25, false)
        }

        CFRunLoopRemoveSource(runLoop, source, .commonModes)
        CFMachPortInvalidate(tap)
    }

    /// Runs for every event. Keep it short: no allocation-heavy work, no logging per event.
    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            let tap = state.withLockUnchecked { state -> CFMachPort? in
                state.reenableCount += 1
                return state.isRunning ? state.tap : nil
            }
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            return Unmanaged.passUnretained(event)
        }

        if let sourceProcessID,
           event.getIntegerValueField(.eventSourceUnixProcessID) != Int64(sourceProcessID) {
            return Unmanaged.passUnretained(event)
        }

        let raw = type.rawValue
        let subtype = raw == EventClassifier.systemDefinedType
            ? event.getIntegerValueField(EventClassifier.subtypeField)
            : 0
        let kind = EventClassifier.kind(type: raw, subtype: subtype)
        let flags = event.flags.rawValue
        let now = ProcessInfo.processInfo.systemUptime

        let block = state.withLockUnchecked { state -> Bool in
            guard state.isRunning else { return false }
            if EventClassifier.isPointerButtonDown(type: raw) {
                state.detector.pointerButtonDown(at: now)
            } else if EventClassifier.isPointerButtonUp(type: raw) {
                state.detector.pointerButtonUp(at: now)
            } else if EventClassifier.isFlagsChanged(type: raw) {
                state.detector.commandKeysChanged(
                    left: flags & EventClassifier.leftCommandMask != 0,
                    right: flags & EventClassifier.rightCommandMask != 0,
                    at: now
                )
            }
            state.seenEvents += 1
            let block = state.policy.blocks(kind)
            if block { state.blockedEvents += 1 }
            return block
        }
        return block ? nil : Unmanaged.passUnretained(event)
    }
}
