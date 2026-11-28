import DeviceActivity
import FamilyControls
import Foundation

public extension DeviceActivityName {
    static let lunarDaily = DeviceActivityName(LunarConstants.dailyActivityRawValue)
}

/// Registers the repeating midnight–midnight schedule and per-limit threshold events.
public final class MonitoringService: @unchecked Sendable {
    public static let shared = MonitoringService()

    private let center = DeviceActivityCenter()

    public init() {}

    /// Stops existing Lunar monitoring and starts a fresh daily schedule from `limits`.
    public func refreshMonitoring(limits: [UsageLimit]) throws {
        let activity = DeviceActivityName.lunarDaily
        center.stopMonitoring([activity])

        let enabled = limits.filter { $0.isEnabled && $0.hasSelection }
        guard !enabled.isEmpty else { return }

        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0, second: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59, second: 59),
            repeats: true
        )

        var events: [DeviceActivityEvent.Name: DeviceActivityEvent] = [:]
        for limit in enabled {
            let selection = limit.selection
            let name = DeviceActivityEvent.Name(limit.id.uuidString)
            events[name] = DeviceActivityEvent(
                applications: selection.applicationTokens,
                categories: selection.categoryTokens,
                webDomains: selection.webDomainTokens,
                threshold: DateComponents(minute: limit.limitMinutes),
                includesPastActivity: true
            )
        }

        try center.startMonitoring(activity, during: schedule, events: events)
    }

    public func stopAll() {
        center.stopMonitoring([.lunarDaily])
    }
}
