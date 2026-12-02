import Foundation
import Observation

/// How many cleans the user has done, stored in `UserDefaults`.
@Observable
final class CleanStats {
    static let countKey = "cleanCount"

    private(set) var count: Int

    @ObservationIgnored private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        count = max(0, defaults.integer(forKey: Self.countKey))
    }

    /// Counts one finished clean and returns its number.
    @discardableResult
    func recordClean() -> Int {
        count += 1
        defaults.set(count, forKey: Self.countKey)
        return count
    }
}
