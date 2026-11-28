import DeviceActivity
import FamilyControls
import LunarShared
import SwiftUI

/// Embeds the DeviceActivityReport extension. Actual per-app/site numbers are
/// rendered inside `LunarReport` for privacy; this view hosts the report and
/// shows whether each limit has already triggered a shield today.
struct UsageReportView: View {
    @EnvironmentObject private var appModel: AppModel

    @State private var context: DeviceActivityReport.Context = .lunarUsage
    @State private var filter: DeviceActivityFilter = Self.makeFilter(limits: [])

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if !appModel.limits.filter(\.isEnabled).isEmpty {
                    limitsProgressSection
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("TODAY")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .tracking(1.2)
                        .foregroundStyle(LunarTheme.tertiaryText)
                        .padding(.horizontal, 28)

                    if appModel.limits.contains(where: { $0.isEnabled && $0.hasSelection }) {
                        DeviceActivityReport(context, filter: filter)
                            .frame(minHeight: 280)
                            .padding(.horizontal, 12)
                    } else {
                        Text("Add an enabled limit to see usage for those apps and sites.")
                            .font(LunarTheme.bodyFont)
                            .foregroundStyle(LunarTheme.secondaryText)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 24)
                    }
                }
            }
            .padding(.bottom, 48)
        }
        .onAppear { refreshFilter() }
        .onChange(of: appModel.limits) { _, _ in
            refreshFilter()
        }
    }

    private var limitsProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("LIMITS")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(1.2)
                .foregroundStyle(LunarTheme.tertiaryText)

            VStack(spacing: 0) {
                let enabled = appModel.limits.filter(\.isEnabled)
                ForEach(Array(enabled.enumerated()), id: \.element.id) { index, limit in
                    LimitProgressRow(
                        limit: limit,
                        isBlocked: appModel.isBlocked(limit)
                    )
                    if index < enabled.count - 1 {
                        Rectangle()
                            .fill(LunarTheme.hairline)
                            .frame(height: 1)
                    }
                }
            }
            .background(LunarTheme.elevated)
        }
        .padding(.horizontal, 28)
    }

    private func refreshFilter() {
        filter = Self.makeFilter(limits: appModel.limits)
    }

    private static func makeFilter(limits: [UsageLimit]) -> DeviceActivityFilter {
        let interval = Calendar.current.dateInterval(of: .day, for: .now)
            ?? DateInterval(start: Date(), end: Date().addingTimeInterval(86400))

        var applications = Set<ApplicationToken>()
        var categories = Set<ActivityCategoryToken>()
        var webDomains = Set<WebDomainToken>()
        for limit in limits where limit.isEnabled {
            let selection = limit.selection
            applications.formUnion(selection.applicationTokens)
            categories.formUnion(selection.categoryTokens)
            webDomains.formUnion(selection.webDomainTokens)
        }

        return DeviceActivityFilter(
            segment: .daily(during: interval),
            devices: .init([.iPhone, .iPad]),
            applications: applications,
            categories: categories,
            webDomains: webDomains
        )
    }
}

struct LimitProgressRow: View {
    let limit: UsageLimit
    let isBlocked: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(limit.name)
                    .font(LunarTheme.headlineFont)
                    .foregroundStyle(LunarTheme.text)
                Spacer()
                Text(isBlocked ? "Limit reached" : "Tracking")
                    .font(LunarTheme.captionFont)
                    .foregroundStyle(isBlocked ? LunarTheme.accent : LunarTheme.secondaryText)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(LunarTheme.progressTrack)
                    Rectangle()
                        .fill(LunarTheme.progressFill)
                        .frame(width: isBlocked ? geo.size.width : 0)
                }
            }
            .frame(height: 2)
            Text("\(limit.selectionSummary) · \(limit.limitLabel)")
                .font(LunarTheme.captionFont)
                .foregroundStyle(LunarTheme.tertiaryText)
        }
        .padding(16)
    }
}

extension DeviceActivityReport.Context {
    /// Must match the context declared in the LunarReport extension.
    static let lunarUsage = Self("LunarUsage")
}
