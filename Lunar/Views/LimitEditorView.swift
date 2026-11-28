import FamilyControls
import LunarShared
import SwiftUI

struct LimitEditorView: View {
    @EnvironmentObject private var appModel: AppModel
    @Environment(\.dismiss) private var dismiss

    let existing: UsageLimit?

    @State private var name: String = ""
    @State private var limitMinutes: Int = 60
    @State private var selection = FamilyActivitySelection()
    @State private var showPicker = false
    @State private var isEnabled = true

    private var isEditing: Bool { existing != nil }

    private var canSave: Bool {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let hasSomething = !selection.applicationTokens.isEmpty
            || !selection.categoryTokens.isEmpty
            || !selection.webDomainTokens.isEmpty
        return !trimmed.isEmpty && hasSomething && limitMinutes >= 1
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LunarTheme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 32) {
                        nameSection
                        selectionSection
                        durationSection
                        if isEditing {
                            deleteSection
                        }
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 12)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle(isEditing ? "Edit limit" : "New limit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(LunarTheme.secondaryText)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .foregroundStyle(canSave ? LunarTheme.text : LunarTheme.tertiaryText)
                        .disabled(!canSave)
                }
            }
            .toolbarBackground(LunarTheme.background, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .familyActivityPicker(isPresented: $showPicker, selection: $selection)
            .onAppear(perform: hydrate)
        }
    }

    private var nameSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Name")
            TextField("e.g. Social", text: $name)
                .font(LunarTheme.bodyFont)
                .foregroundStyle(LunarTheme.text)
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .background(LunarTheme.elevated)
                .tint(LunarTheme.accent)
        }
    }

    private var selectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Apps & websites")
            Button {
                showPicker = true
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selectionSummary)
                            .font(LunarTheme.bodyFont)
                            .foregroundStyle(LunarTheme.text)
                        Text("Apps, categories, and web domains")
                            .font(LunarTheme.captionFont)
                            .foregroundStyle(LunarTheme.secondaryText)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(LunarTheme.tertiaryText)
                }
                .padding(16)
                .background(LunarTheme.elevated)
            }
            .buttonStyle(.plain)
        }
    }

    private var durationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Daily limit")
            HStack {
                Stepper(value: $limitMinutes, in: 1...720, step: minuteStep) {
                    Text(formattedDuration)
                        .font(LunarTheme.monoFont)
                        .foregroundStyle(LunarTheme.text)
                }
                .tint(LunarTheme.accent)
            }
            .padding(16)
            .background(LunarTheme.elevated)

            HStack(spacing: 18) {
                ForEach([15, 30, 60, 90, 120], id: \.self) { minutes in
                    Button {
                        limitMinutes = minutes
                    } label: {
                        Text(presetLabel(minutes))
                            .font(LunarTheme.captionFont.weight(.medium))
                            .foregroundStyle(limitMinutes == minutes ? LunarTheme.text : LunarTheme.secondaryText)
                            .overlay(alignment: .bottom) {
                                Rectangle()
                                    .fill(limitMinutes == minutes ? LunarTheme.accent.opacity(0.7) : Color.clear)
                                    .frame(height: 1)
                                    .offset(y: 6)
                            }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.top, 4)
        }
    }

    private var deleteSection: some View {
        Button(role: .destructive) {
            if let existing {
                appModel.delete(existing)
                dismiss()
            }
        } label: {
            Text("Delete limit")
                .font(LunarTheme.bodyFont)
                .foregroundStyle(Color(red: 0.85, green: 0.45, blue: 0.45))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .padding(.top, 12)
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 11, weight: .semibold, design: .rounded))
            .tracking(1.2)
            .foregroundStyle(LunarTheme.tertiaryText)
    }

    private var selectionSummary: String {
        let apps = selection.applicationTokens.count
        let cats = selection.categoryTokens.count
        let webs = selection.webDomainTokens.count
        if apps + cats + webs == 0 { return "Choose activities" }
        var parts: [String] = []
        if apps > 0 { parts.append("\(apps) app\(apps == 1 ? "" : "s")") }
        if cats > 0 { parts.append("\(cats) categor\(cats == 1 ? "y" : "ies")") }
        if webs > 0 { parts.append("\(webs) site\(webs == 1 ? "" : "s")") }
        return parts.joined(separator: " · ")
    }

    private var formattedDuration: String {
        if limitMinutes < 60 {
            return "\(limitMinutes) minutes"
        }
        let h = limitMinutes / 60
        let m = limitMinutes % 60
        if m == 0 { return "\(h) hour\(h == 1 ? "" : "s")" }
        return "\(h)h \(m)m"
    }

    private var minuteStep: Int {
        limitMinutes >= 120 ? 15 : (limitMinutes >= 60 ? 10 : 5)
    }

    private func presetLabel(_ minutes: Int) -> String {
        if minutes < 60 { return "\(minutes)m" }
        let h = minutes / 60
        let m = minutes % 60
        return m == 0 ? "\(h)h" : "\(h)h\(m)"
    }

    private func hydrate() {
        guard let existing else {
            name = ""
            limitMinutes = 60
            selection = FamilyActivitySelection()
            isEnabled = true
            return
        }
        name = existing.name
        limitMinutes = existing.limitMinutes
        selection = existing.selection
        isEnabled = existing.isEnabled
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let limit = UsageLimit(
            id: existing?.id ?? UUID(),
            name: trimmed,
            limitMinutes: limitMinutes,
            isEnabled: isEnabled,
            selection: selection
        )
        appModel.save(limit)
        dismiss()
    }
}
