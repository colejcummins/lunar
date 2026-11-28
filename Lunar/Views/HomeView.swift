import LunarShared
import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var appModel: AppModel
    @State private var showEditor = false
    @State private var editingLimit: UsageLimit?
    @State private var selectedTab: Tab = .limits

    private enum Tab: String, CaseIterable {
        case limits = "Limits"
        case usage = "Today"
    }

    var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 28)
                .padding(.top, 20)
                .padding(.bottom, 24)

            tabPicker
                .padding(.horizontal, 28)
                .padding(.bottom, 20)

            Group {
                switch selectedTab {
                case .limits:
                    LimitsListView(
                        onAdd: {
                            editingLimit = nil
                            showEditor = true
                        },
                        onEdit: { limit in
                            editingLimit = limit
                            showEditor = true
                        }
                    )
                case .usage:
                    UsageReportView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $showEditor) {
            LimitEditorView(existing: editingLimit)
                .environmentObject(appModel)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .preferredColorScheme(.dark)
        }
        .alert("Something went wrong", isPresented: Binding(
            get: { appModel.lastError != nil },
            set: { if !$0 { appModel.lastError = nil } }
        )) {
            Button("OK", role: .cancel) { appModel.lastError = nil }
        } message: {
            Text(appModel.lastError ?? "")
        }
    }

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Lunar")
                    .font(LunarTheme.titleFont)
                    .foregroundStyle(LunarTheme.text)
                Text(subtitle)
                    .font(LunarTheme.captionFont)
                    .foregroundStyle(LunarTheme.secondaryText)
            }
            Spacer()
            if selectedTab == .limits {
                Button {
                    editingLimit = nil
                    showEditor = true
                } label: {
                    Text("Add")
                        .font(LunarTheme.captionFont.weight(.semibold))
                        .foregroundStyle(LunarTheme.text)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(LunarTheme.elevated)
                }
                .accessibilityLabel("Add limit")
            }
        }
    }

    private var subtitle: String {
        switch selectedTab {
        case .limits:
            let count = appModel.limits.count
            if count == 0 { return "No limits yet" }
            return "\(count) limit\(count == 1 ? "" : "s")"
        case .usage:
            return "Usage toward your limits"
        }
    }

    private var tabPicker: some View {
        HStack(spacing: 28) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        selectedTab = tab
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(tab.rawValue)
                            .font(LunarTheme.captionFont.weight(.semibold))
                            .foregroundStyle(selectedTab == tab ? LunarTheme.text : LunarTheme.secondaryText)
                        Rectangle()
                            .fill(selectedTab == tab ? LunarTheme.accent.opacity(0.7) : Color.clear)
                            .frame(height: 1)
                    }
                    .fixedSize()
                }
                .buttonStyle(.plain)
            }
            Spacer(minLength: 0)
        }
    }
}

struct LimitsListView: View {
    @EnvironmentObject private var appModel: AppModel
    var onAdd: () -> Void
    var onEdit: (UsageLimit) -> Void

    var body: some View {
        if appModel.limits.isEmpty {
            emptyState
        } else {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(appModel.limits.enumerated()), id: \.element.id) { index, limit in
                        LimitRowView(
                            limit: limit,
                            isBlocked: appModel.isBlocked(limit),
                            onToggle: { enabled in
                                appModel.setEnabled(limit, enabled: enabled)
                            }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture { onEdit(limit) }
                        .contextMenu {
                            Button("Edit") { onEdit(limit) }
                            Button(limit.isEnabled ? "Disable" : "Enable") {
                                appModel.setEnabled(limit, enabled: !limit.isEnabled)
                            }
                            Button("Delete", role: .destructive) {
                                appModel.delete(limit)
                            }
                        }

                        if index < appModel.limits.count - 1 {
                            Rectangle()
                                .fill(LunarTheme.hairline)
                                .frame(height: 1)
                                .padding(.leading, 28)
                        }
                    }
                }
                .padding(.bottom, 48)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("Set a daily budget\nfor what distracts you.")
                .font(LunarTheme.bodyFont)
                .foregroundStyle(LunarTheme.secondaryText)
                .multilineTextAlignment(.center)
            Button(action: onAdd) {
                Text("Create a limit")
                    .font(LunarTheme.headlineFont)
                    .foregroundStyle(LunarTheme.background)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 14)
                    .background(LunarTheme.text)
            }
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 28)
    }
}

struct LimitRowView: View {
    let limit: UsageLimit
    let isBlocked: Bool
    var onToggle: (Bool) -> Void

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(limit.name)
                        .font(LunarTheme.headlineFont)
                        .foregroundStyle(limit.isEnabled ? LunarTheme.text : LunarTheme.secondaryText)
                    if isBlocked {
                        Text("Blocked")
                            .font(LunarTheme.captionFont.weight(.medium))
                            .foregroundStyle(LunarTheme.accent)
                    }
                }
                Text(limit.selectionSummary)
                    .font(LunarTheme.captionFont)
                    .foregroundStyle(LunarTheme.secondaryText)
                Text(limit.limitLabel)
                    .font(LunarTheme.captionFont)
                    .foregroundStyle(LunarTheme.tertiaryText)
            }
            Spacer(minLength: 8)
            Toggle("", isOn: Binding(
                get: { limit.isEnabled },
                set: onToggle
            ))
            .labelsHidden()
            .tint(LunarTheme.accent)
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 20)
        .opacity(limit.isEnabled ? 1 : 0.55)
    }
}
