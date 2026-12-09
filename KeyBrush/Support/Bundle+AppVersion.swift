import Foundation

extension Bundle {
    /// The version people see, such as "1.0.0" (CFBundleShortVersionString).
    var appVersion: String {
        object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
    }
}
