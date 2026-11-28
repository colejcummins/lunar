import DeviceActivity
import FamilyControls
import Foundation
import LunarShared
import ManagedSettings
import SwiftUI

@MainActor
final class AppModel: ObservableObject {
    @Published var authorizationStatus: AuthorizationStatus = AuthorizationCenter.shared.authorizationStatus
    @Published var limits: [UsageLimit] = []
    @Published var blockedIDs: Set<UUID> = []
    @Published var isRequestingAuth = false
    @Published var lastError: String?

    private let limitStore = LimitStore.shared
    private let monitoring = MonitoringService.shared

    init() {
        reload()
    }

    var isAuthorized: Bool {
        authorizationStatus == .approved
    }

    func reload() {
        limits = limitStore.loadLimits().sorted {
            $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
        }
        blockedIDs = limitStore.blockedLimitIDs()
    }

    func refreshAuthorizationStatus() async {
        authorizationStatus = AuthorizationCenter.shared.authorizationStatus
    }

    func requestAuthorization() async {
        isRequestingAuth = true
        lastError = nil
        defer { isRequestingAuth = false }
        do {
            try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
            authorizationStatus = AuthorizationCenter.shared.authorizationStatus
        } catch {
            lastError = error.localizedDescription
        }
    }

    func save(_ limit: UsageLimit) {
        limitStore.upsert(limit)
        reload()
        syncMonitoringAndShields()
    }

    func delete(_ limit: UsageLimit) {
        limitStore.remove(id: limit.id)
        reload()
        syncMonitoringAndShields()
    }

    func setEnabled(_ limit: UsageLimit, enabled: Bool) {
        var updated = limit
        updated.isEnabled = enabled
        if !enabled {
            limitStore.unmarkBlocked(limit.id)
        }
        limitStore.upsert(updated)
        reload()
        syncMonitoringAndShields()
    }

    /// Re-register DeviceActivity thresholds and refresh ManagedSettings from blocked set.
    func syncMonitoringAndShields() {
        lastError = nil
        do {
            try monitoring.refreshMonitoring(limits: limits)
            ShieldEnforcer.reapplyBlocked(using: limitStore)
            blockedIDs = limitStore.blockedLimitIDs()
        } catch {
            lastError = "Could not update monitoring: \(error.localizedDescription)"
        }
    }

    func isBlocked(_ limit: UsageLimit) -> Bool {
        blockedIDs.contains(limit.id)
    }
}
