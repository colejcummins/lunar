import Foundation
import ManagedSettings

/// Shared identifiers used by the app and all Screen Time extensions.
public enum LunarConstants {
    /// App Group — change alongside bundle IDs in entitlements / project settings.
    public static let appGroupID = "group.com.example.lunar.shared"

    /// Named ManagedSettings store shared across the app and extensions.
    public static let managedStoreName = ManagedSettingsStore.Name("lunar")

    public static let limitsStorageKey = "lunar.usageLimits"
    public static let blockedLimitIDsKey = "lunar.blockedLimitIDs"

    /// DeviceActivityName.rawValue for the repeating daily schedule.
    public static let dailyActivityRawValue = "lunar.daily"
}
