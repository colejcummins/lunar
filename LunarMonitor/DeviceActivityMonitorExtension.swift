import DeviceActivity
import Foundation
import LunarShared
import ManagedSettings

/// Runs when daily thresholds are hit or the day rolls over.
/// Principal class for the Device Activity Monitor extension.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let limitStore = LimitStore.shared

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // New monitoring day — clear yesterday's blocks.
        guard activity == .lunarDaily else { return }
        limitStore.clearBlocked()
        ShieldEnforcer.clearAll()
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
        // End of day fallback: ensure shields are cleared before the next interval starts.
        guard activity == .lunarDaily else { return }
        limitStore.clearBlocked()
        ShieldEnforcer.clearAll()
    }

    override func eventDidReachThreshold(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventDidReachThreshold(event, activity: activity)
        guard activity == .lunarDaily,
              let id = UUID(uuidString: event.rawValue),
              let limit = limitStore.limit(id: id),
              limit.isEnabled
        else { return }

        limitStore.markBlocked(id)
        ShieldEnforcer.reapplyBlocked(using: limitStore)
    }

    override func eventWillReachThresholdWarning(
        _ event: DeviceActivityEvent.Name,
        activity: DeviceActivityName
    ) {
        super.eventWillReachThresholdWarning(event, activity: activity)
        // Optional pre-limit hook — Lunar keeps the shield moment at the true threshold.
    }
}
