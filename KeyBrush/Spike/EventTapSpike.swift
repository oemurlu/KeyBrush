// Phase 0 feasibility spike. Throwaway code: it answers "can an active
// event tap still block input on this macOS version?" and is then deleted.

import AppKit
import os

nonisolated enum TapMode: String, CaseIterable, Identifiable, Sendable {
    case activeFilter = "Active (block)"
    case listenOnly = "Listen only"
    var id: Self { self }
}

nonisolated enum TapLocation: String, CaseIterable, Identifiable, Sendable {
    case hid = "HID"
    case session = "Session"
    var id: Self { self }

    var cgLocation: CGEventTapLocation {
        self == .hid ? .cghidEventTap : .cgSessionEventTap
    }
}

nonisolated struct SpikeConfig: Sendable {
    var mode: TapMode
    var location: TapLocation
    var blockKeyboard: Bool
    var blockPointer: Bool
    var duration: TimeInterval
}

nonisolated struct SpikeSnapshot: Sendable {
    /// Raw event type -> (seen, blocked)
    var counts: [UInt32: (seen: Int, blocked: Int)] = [:]
    var recent: [String] = []
    var reenableCount = 0
    var isRunning = false
}

/// Owns one CGEvent tap running on its own thread.
nonisolated final class EventTapSpike: @unchecked Sendable {
    static let keyboardTypes: Set<UInt32> = [
        CGEventType.keyDown.rawValue,
        CGEventType.keyUp.rawValue,
        CGEventType.flagsChanged.rawValue,
        14, // NSEvent.EventType.systemDefined: media, brightness, volume keys
    ]

    private let state = OSAllocatedUnfairLock(initialState: SpikeSnapshot())
    private let logger = Logger(subsystem: "com.oemurlu.KeyBrush", category: "spike")

    // Written before the tap thread starts, then only read.
    private var config = SpikeConfig(mode: .activeFilter, location: .hid,
                                     blockKeyboard: true, blockPointer: true, duration: 10)
    private var tap: CFMachPort?
    private var runLoop: CFRunLoop?
    private var generation = 0

    /// Returns nil on success, otherwise an error message.
    func start(_ config: SpikeConfig) -> String? {
        guard !snapshot().isRunning else { return "Already running" }
        self.config = config
        state.withLock { $0 = SpikeSnapshot(isRunning: true) }

        let options: CGEventTapOptions = config.mode == .activeFilter ? .defaultTap : .listenOnly
        let refcon = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: config.location.cgLocation,
            place: .headInsertEventTap,
            options: options,
            eventsOfInterest: CGEventMask.max,
            callback: { _, type, event, refcon in
                guard let refcon else { return Unmanaged.passUnretained(event) }
                let spike = Unmanaged<EventTapSpike>.fromOpaque(refcon).takeUnretainedValue()
                return spike.handle(type: type, event: event)
            },
            userInfo: refcon
        ) else {
            state.withLock { $0.isRunning = false }
            logger.error("tapCreate returned nil")
            return "CGEvent.tapCreate returned nil (missing permission?)"
        }
        self.tap = tap

        let ready = DispatchSemaphore(value: 0)
        let thread = Thread { [self] in
            // Read through self: CFMachPort is not Sendable.
            guard let tap = self.tap else { ready.signal(); return }
            let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
            let loop = CFRunLoopGetCurrent()
            CFRunLoopAddSource(loop, source, .commonModes)
            CGEvent.tapEnable(tap: tap, enable: true)
            self.runLoop = loop
            ready.signal()
            CFRunLoopRun()
            CFRunLoopRemoveSource(loop, source, .commonModes)
            CFMachPortInvalidate(tap)
            self.logger.info("tap thread finished")
        }
        thread.name = "KeyBrush.EventTap"
        thread.qualityOfService = .userInteractive
        thread.start()
        ready.wait()

        // Safety net: unlock after `duration` no matter what the UI does.
        generation += 1
        let myGeneration = generation
        DispatchQueue.global().asyncAfter(deadline: .now() + config.duration) { [self] in
            if generation == myGeneration { stop() }
        }
        logger.info("tap started: \(config.mode.rawValue), \(config.location.rawValue)")
        return nil
    }

    func stop() {
        guard let tap, let runLoop else { return }
        CGEvent.tapEnable(tap: tap, enable: false)
        CFRunLoopStop(runLoop)
        self.tap = nil
        self.runLoop = nil
        state.withLock { $0.isRunning = false }
        logger.info("tap stopped")
    }

    func snapshot() -> SpikeSnapshot {
        state.withLock { $0 }
    }

    // Runs on the tap thread for every event.
    private func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap { CGEvent.tapEnable(tap: tap, enable: true) }
            state.withLock {
                $0.reenableCount += 1
                Self.append("⚠️ re-enabled after \(Self.name(of: type.rawValue))", to: &$0.recent)
            }
            logger.warning("tap disabled by system, re-enabled")
            return Unmanaged.passUnretained(event)
        }

        let raw = type.rawValue
        var isKeyboard = Self.keyboardTypes.contains(raw)
        if raw == 14 {
            // Subtype 8 = media/brightness/volume keys; 7 = aux mouse buttons.
            isKeyboard = Self.subtype(of: event) == 8
        }
        let block = config.mode == .activeFilter
            && (isKeyboard ? config.blockKeyboard : config.blockPointer)
        let detail = Self.describe(type: raw, event: event)

        state.withLock {
            var entry = $0.counts[raw] ?? (0, 0)
            entry.seen += 1
            if block { entry.blocked += 1 }
            $0.counts[raw] = entry
            if let detail {
                Self.append("\(block ? "⛔️" : "➡️") \(detail)", to: &$0.recent)
            }
        }
        return block ? nil : Unmanaged.passUnretained(event)
    }

    // NSEvent(cgEvent:) must not be called here: for Caps Lock it calls into
    // HIToolbox, which asserts it is on the main queue and crashes the tap thread.
    // These undocumented raw fields were found by probing a known NSEvent.
    private static func subtype(of event: CGEvent) -> Int64 {
        event.getIntegerValueField(CGEventField(rawValue: 99)!)
    }

    private static func data1(of event: CGEvent) -> Int64 {
        event.getIntegerValueField(CGEventField(rawValue: 149)!)
    }

    private static func append(_ line: String, to list: inout [String]) {
        list.insert(line, at: 0)
        if list.count > 60 { list.removeLast() }
    }

    /// A short log line, or nil for noisy events (moves, drags).
    private static func describe(type: UInt32, event: CGEvent) -> String? {
        switch type {
        case CGEventType.keyDown.rawValue, CGEventType.keyUp.rawValue, CGEventType.flagsChanged.rawValue:
            let code = event.getIntegerValueField(.keyboardEventKeycode)
            let flags = String(event.flags.rawValue, radix: 16)
            return "\(name(of: type)) keyCode=\(code) flags=0x\(flags)"
        case 14:
            let data1 = Self.data1(of: event)
            let key = (data1 & 0xFFFF_0000) >> 16
            let down = ((data1 & 0xFF00) >> 8) == 0x0A
            return "systemDefined subtype=\(subtype(of: event)) key=\(key) \(down ? "down" : "up")"
        case CGEventType.mouseMoved.rawValue,
             CGEventType.leftMouseDragged.rawValue,
             CGEventType.rightMouseDragged.rawValue,
             CGEventType.otherMouseDragged.rawValue,
             CGEventType.scrollWheel.rawValue,
             34, 29: // pressure, gesture: very frequent
            return nil
        default:
            return name(of: type)
        }
    }

    static func name(of type: UInt32) -> String {
        switch type {
        case 1: "leftMouseDown"
        case 2: "leftMouseUp"
        case 3: "rightMouseDown"
        case 4: "rightMouseUp"
        case 5: "mouseMoved"
        case 6: "leftMouseDragged"
        case 7: "rightMouseDragged"
        case 10: "keyDown"
        case 11: "keyUp"
        case 12: "flagsChanged"
        case 14: "systemDefined"
        case 18: "rotate"
        case 19: "beginGesture"
        case 20: "endGesture"
        case 22: "scrollWheel"
        case 23: "tabletPointer"
        case 24: "tabletProximity"
        case 25: "otherMouseDown"
        case 26: "otherMouseUp"
        case 27: "otherMouseDragged"
        case 29: "gesture"
        case 30: "magnify"
        case 31: "swipe"
        case 32: "smartMagnify"
        case 34: "pressure"
        case 37: "directTouch"
        case 38: "changeMode"
        case CGEventType.tapDisabledByTimeout.rawValue: "tapDisabledByTimeout"
        case CGEventType.tapDisabledByUserInput.rawValue: "tapDisabledByUserInput"
        default: "type \(type)"
        }
    }
}
