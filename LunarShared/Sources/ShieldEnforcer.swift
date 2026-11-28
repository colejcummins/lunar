import Foundation
import FamilyControls
import ManagedSettings

/// Applies / clears Managed Settings shields for one or more limits.
public enum ShieldEnforcer {
    public static var store: ManagedSettingsStore {
        ManagedSettingsStore(named: LunarConstants.managedStoreName)
    }

    /// Rebuild shields from every limit currently marked blocked.
    public static func reapplyBlocked(using limitStore: LimitStore = .shared) {
        let blocked = limitStore.blockedLimits()
        apply(limits: blocked)
    }

    public static func apply(limit: UsageLimit) {
        apply(limits: [limit])
    }

    public static func apply(limits: [UsageLimit]) {
        var applications = Set<ApplicationToken>()
        var categories = Set<ActivityCategoryToken>()
        var webDomains = Set<WebDomainToken>()

        for limit in limits where limit.isEnabled {
            let selection = limit.selection
            applications.formUnion(selection.applicationTokens)
            categories.formUnion(selection.categoryTokens)
            webDomains.formUnion(selection.webDomainTokens)
        }

        let managed = store
        managed.shield.applications = applications.isEmpty ? nil : applications
        managed.shield.applicationCategories = categories.isEmpty ? nil : .specific(categories)
        managed.shield.webDomainCategories = categories.isEmpty ? nil : .specific(categories)
        managed.shield.webDomains = webDomains.isEmpty ? nil : webDomains
    }

    /// Clears Lunar's named store entirely (used at day rollover).
    public static func clearAll() {
        store.clearAllSettings()
    }
}
