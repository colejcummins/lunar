import SwiftUI

struct UsageReportView: View {
    let configuration: UsageConfiguration

    private let background = Color(red: 0.039, green: 0.039, blue: 0.043)
    private let text = Color(red: 0.945, green: 0.941, blue: 0.925)
    private let secondary = Color(red: 0.45, green: 0.45, blue: 0.47)
    private let tertiary = Color(red: 0.32, green: 0.32, blue: 0.34)
    private let elevated = Color(red: 0.075, green: 0.075, blue: 0.082)
    private let accent = Color(red: 0.72, green: 0.74, blue: 0.78)
    private let hairline = Color.white.opacity(0.08)

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline) {
                Text(format(configuration.totalDuration))
                    .font(.system(.title, design: .rounded).weight(.medium))
                    .foregroundStyle(text)
                Text("today")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(secondary)
                Spacer()
            }
            .padding(.horizontal, 16)

            if configuration.entries.isEmpty {
                Text("No usage recorded yet today.")
                    .font(.system(.body, design: .rounded))
                    .foregroundStyle(secondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 24)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(configuration.entries.prefix(12).enumerated()), id: \.element.id) { index, entry in
                        row(entry)
                        if index < min(11, configuration.entries.count - 1) {
                            Rectangle()
                                .fill(hairline)
                                .frame(height: 1)
                                .padding(.leading, 16)
                        }
                    }
                }
                .background(elevated)
                .padding(.horizontal, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(background)
    }

    private func row(_ entry: AppUsageEntry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon(for: entry.kind))
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(accent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.displayName)
                    .font(.system(.body, design: .rounded).weight(.medium))
                    .foregroundStyle(text)
                    .lineLimit(1)
                Text(kindLabel(entry.kind))
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(tertiary)
            }
            Spacer()
            Text(format(entry.duration))
                .font(.system(.body, design: .monospaced).weight(.medium))
                .foregroundStyle(secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private func icon(for kind: AppUsageEntry.Kind) -> String {
        switch kind {
        case .application: return "app.dashed"
        case .webDomain: return "globe"
        case .category: return "square.grid.2x2"
        }
    }

    private func kindLabel(_ kind: AppUsageEntry.Kind) -> String {
        switch kind {
        case .application: return "App"
        case .webDomain: return "Website"
        case .category: return "Category"
        }
    }

    private func format(_ interval: TimeInterval) -> String {
        let total = Int(interval.rounded())
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        if minutes > 0 {
            return "\(minutes)m"
        }
        let seconds = total % 60
        return "\(seconds)s"
    }
}
