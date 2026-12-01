// Phase 0 feasibility spike. Throwaway code.
//
// Opens HID devices with kIOHIDOptionsTypeSeizeDevice. While a device is
// seized, its reports should go only to this process and never reach the
// WindowServer, so system hotkeys cannot fire either. The seize ends when
// the device is closed or this process exits.

import Foundation
import IOKit.hid

struct SeizeResult: Identifiable {
    let id = UUID()
    let name: String
    let detail: String
    let status: IOReturn

    var ok: Bool { status == kIOReturnSuccess }

    var line: String {
        let code = ok ? "seized" : String(format: "failed 0x%08x", UInt32(bitPattern: status))
        return "\(ok ? "✅" : "❌") \(name) [\(detail)] — \(code)"
    }
}

final class HIDSeizer {
    private var manager: IOHIDManager?
    private var seized: [IOHIDDevice] = []

    /// Seizes every matching device and returns one result per device.
    func seize(keyboard: Bool, pointer: Bool) -> [SeizeResult] {
        release()

        var matches: [[String: Int]] = []
        if keyboard {
            matches.append(Self.match(kHIDPage_GenericDesktop, kHIDUsage_GD_Keyboard))
            matches.append(Self.match(kHIDPage_Consumer, kHIDUsage_Csmr_ConsumerControl))
        }
        if pointer {
            matches.append(Self.match(kHIDPage_GenericDesktop, kHIDUsage_GD_Mouse))
            matches.append(Self.match(kHIDPage_GenericDesktop, kHIDUsage_GD_Pointer))
            matches.append(Self.match(kHIDPage_Digitizer, kHIDUsage_Dig_TouchPad))
        }
        guard !matches.isEmpty else { return [] }

        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatchingMultiple(manager, matches as CFArray)
        let openStatus = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        self.manager = manager
        guard openStatus == kIOReturnSuccess else {
            return [SeizeResult(name: "IOHIDManagerOpen", detail: "", status: openStatus)]
        }

        let devices = (IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice>) ?? []
        var results: [SeizeResult] = []
        for device in devices.sorted(by: { Self.name(of: $0) < Self.name(of: $1) }) {
            let status = IOHIDDeviceOpen(device, IOOptionBits(kIOHIDOptionsTypeSeizeDevice))
            if status == kIOReturnSuccess { seized.append(device) }
            results.append(SeizeResult(name: Self.name(of: device), detail: Self.detail(of: device), status: status))
        }
        return results
    }

    func release() {
        for device in seized {
            IOHIDDeviceClose(device, IOOptionBits(kIOHIDOptionsTypeSeizeDevice))
        }
        seized.removeAll()
        if let manager {
            IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        }
        manager = nil
    }

    private static func match(_ page: Int, _ usage: Int) -> [String: Int] {
        [kIOHIDDeviceUsagePageKey: page, kIOHIDDeviceUsageKey: usage]
    }

    private static func property(_ device: IOHIDDevice, _ key: String) -> Any? {
        IOHIDDeviceGetProperty(device, key as CFString)
    }

    private static func name(of device: IOHIDDevice) -> String {
        property(device, kIOHIDProductKey) as? String ?? "Unknown device"
    }

    private static func detail(of device: IOHIDDevice) -> String {
        let transport = property(device, kIOHIDTransportKey) as? String ?? "?"
        let builtIn = (property(device, kIOHIDBuiltInKey) as? NSNumber)?.boolValue ?? false
        let page = (property(device, kIOHIDPrimaryUsagePageKey) as? NSNumber)?.intValue ?? 0
        let usage = (property(device, kIOHIDPrimaryUsageKey) as? NSNumber)?.intValue ?? 0
        return "\(transport)\(builtIn ? ", built-in" : ""), usage \(page):\(usage)"
    }
}
