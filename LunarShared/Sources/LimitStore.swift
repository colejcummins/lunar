import Foundation
import FamilyControls

/// Persists limits and blocked-state in the shared App Group so extensions can read them.
public final class LimitStore: @unchecked Sendable {
    public static let shared = LimitStore()

    private let defaults: UserDefaults
    private let encoder = PropertyListEncoder()
    private let decoder = PropertyListDecoder()
    private let lock = NSLock()

    public init(suiteName: String = LunarConstants.appGroupID) {
        self.defaults = UserDefaults(suiteName: suiteName) ?? .standard
    }

    // MARK: - Limits

    public func loadLimits() -> [UsageLimit] {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: LunarConstants.limitsStorageKey) else {
            return []
        }
        return (try? decoder.decode([UsageLimit].self, from: data)) ?? []
    }

    public func saveLimits(_ limits: [UsageLimit]) {
        lock.lock()
        defer { lock.unlock() }
        guard let data = try? encoder.encode(limits) else { return }
        defaults.set(data, forKey: LunarConstants.limitsStorageKey)
        defaults.synchronize()
    }

    public func limit(id: UUID) -> UsageLimit? {
        loadLimits().first { $0.id == id }
    }

    public func upsert(_ limit: UsageLimit) {
        var limits = loadLimits()
        if let index = limits.firstIndex(where: { $0.id == limit.id }) {
            limits[index] = limit
        } else {
            limits.append(limit)
        }
        saveLimits(limits)
    }

    public func remove(id: UUID) {
        var limits = loadLimits()
        limits.removeAll { $0.id == id }
        saveLimits(limits)
        unmarkBlocked(id)
    }

    // MARK: - Blocked state (limits that already hit today's threshold)

    public func blockedLimitIDs() -> Set<UUID> {
        lock.lock()
        defer { lock.unlock() }
        guard let raw = defaults.array(forKey: LunarConstants.blockedLimitIDsKey) as? [String] else {
            return []
        }
        return Set(raw.compactMap(UUID.init(uuidString:)))
    }

    public func markBlocked(_ id: UUID) {
        lock.lock()
        defer { lock.unlock() }
        var ids = Set((defaults.array(forKey: LunarConstants.blockedLimitIDsKey) as? [String] ?? [])
            .compactMap(UUID.init(uuidString:)))
        ids.insert(id)
        defaults.set(ids.map(\.uuidString), forKey: LunarConstants.blockedLimitIDsKey)
        defaults.synchronize()
    }

    public func unmarkBlocked(_ id: UUID) {
        lock.lock()
        defer { lock.unlock() }
        var ids = Set((defaults.array(forKey: LunarConstants.blockedLimitIDsKey) as? [String] ?? [])
            .compactMap(UUID.init(uuidString:)))
        ids.remove(id)
        defaults.set(ids.map(\.uuidString), forKey: LunarConstants.blockedLimitIDsKey)
        defaults.synchronize()
    }

    public func clearBlocked() {
        lock.lock()
        defer { lock.unlock() }
        defaults.set([String](), forKey: LunarConstants.blockedLimitIDsKey)
        defaults.synchronize()
    }

    public func blockedLimits() -> [UsageLimit] {
        let blocked = blockedLimitIDs()
        return loadLimits().filter { blocked.contains($0.id) && $0.isEnabled }
    }

    public func isBlocked(_ id: UUID) -> Bool {
        blockedLimitIDs().contains(id)
    }
}
