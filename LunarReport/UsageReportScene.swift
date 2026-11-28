import DeviceActivity
import Foundation
import SwiftUI

extension DeviceActivityReport.Context {
    static let lunarUsage = Self("LunarUsage")
}

struct AppUsageEntry: Identifiable, Sendable {
    var id: String
    var displayName: String
    var duration: TimeInterval
    var kind: Kind

    enum Kind: Sendable {
        case application
        case webDomain
        case category
    }
}

struct UsageConfiguration: Sendable {
    var totalDuration: TimeInterval
    var entries: [AppUsageEntry]
}

struct UsageReportScene: DeviceActivityReportScene {
    let context: DeviceActivityReport.Context = .lunarUsage
    let content: (UsageConfiguration) -> UsageReportView

    func makeConfiguration(
        representing data: DeviceActivityResults<DeviceActivityData>
    ) async -> UsageConfiguration {
        var totals: [String: (name: String, duration: TimeInterval, kind: AppUsageEntry.Kind)] = [:]
        var grandTotal: TimeInterval = 0

        for await deviceData in data {
            for await segment in deviceData.activitySegments {
                grandTotal += segment.totalActivityDuration

                for await categoryActivity in segment.categories {
                    for await appActivity in categoryActivity.applications {
                        let application = appActivity.application
                        let name = application.localizedDisplayName
                            ?? application.bundleIdentifier
                            ?? "App"
                        let key = "app:" + (application.bundleIdentifier ?? name)
                        let prior = totals[key]?.duration ?? 0
                        let next = prior + appActivity.totalActivityDuration
                        totals[key] = (name, next, .application)
                    }

                    for await webActivity in categoryActivity.webDomains {
                        let domain = webActivity.webDomain.domain ?? "Website"
                        let key = "web:" + domain
                        let prior = totals[key]?.duration ?? 0
                        let next = prior + webActivity.totalActivityDuration
                        totals[key] = (domain, next, .webDomain)
                    }
                }
            }
        }

        let entries = totals
            .map { key, value in
                AppUsageEntry(
                    id: key,
                    displayName: value.name,
                    duration: value.duration,
                    kind: value.kind
                )
            }
            .filter { $0.duration > 0 }
            .sorted { $0.duration > $1.duration }

        return UsageConfiguration(totalDuration: grandTotal, entries: entries)
    }
}
