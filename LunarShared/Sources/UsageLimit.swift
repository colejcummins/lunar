import Foundation
import FamilyControls

/// A user-defined daily usage budget for a `FamilyActivitySelection`.
public struct UsageLimit: Codable, Identifiable, Equatable, Hashable {
    public var id: UUID
    public var name: String
    /// Daily allowance in whole minutes.
    public var limitMinutes: Int
    public var isEnabled: Bool
    /// Encoded `FamilyActivitySelection` (opaque tokens).
    public var selectionData: Data

    public init(
        id: UUID = UUID(),
        name: String,
        limitMinutes: Int,
        isEnabled: Bool = true,
        selection: FamilyActivitySelection
    ) {
        self.id = id
        self.name = name
        self.limitMinutes = max(1, limitMinutes)
        self.isEnabled = isEnabled
        self.selectionData = (try? PropertyListEncoder().encode(selection)) ?? Data()
    }

    public init(
        id: UUID = UUID(),
        name: String,
        limitMinutes: Int,
        isEnabled: Bool = true,
        selectionData: Data
    ) {
        self.id = id
        self.name = name
        self.limitMinutes = max(1, limitMinutes)
        self.isEnabled = isEnabled
        self.selectionData = selectionData
    }

    public var selection: FamilyActivitySelection {
        get {
            (try? PropertyListDecoder().decode(FamilyActivitySelection.self, from: selectionData))
                ?? FamilyActivitySelection()
        }
        set {
            selectionData = (try? PropertyListEncoder().encode(newValue)) ?? Data()
        }
    }

    public var hasSelection: Bool {
        let s = selection
        return !s.applicationTokens.isEmpty
            || !s.categoryTokens.isEmpty
            || !s.webDomainTokens.isEmpty
    }

    public var selectionSummary: String {
        let s = selection
        var parts: [String] = []
        if !s.applicationTokens.isEmpty {
            parts.append("\(s.applicationTokens.count) app\(s.applicationTokens.count == 1 ? "" : "s")")
        }
        if !s.categoryTokens.isEmpty {
            parts.append("\(s.categoryTokens.count) categor\(s.categoryTokens.count == 1 ? "y" : "ies")")
        }
        if !s.webDomainTokens.isEmpty {
            parts.append("\(s.webDomainTokens.count) site\(s.webDomainTokens.count == 1 ? "" : "s")")
        }
        return parts.isEmpty ? "Nothing selected" : parts.joined(separator: " · ")
    }

    public var limitLabel: String {
        if limitMinutes < 60 {
            return "\(limitMinutes) min / day"
        }
        let hours = limitMinutes / 60
        let mins = limitMinutes % 60
        if mins == 0 {
            return "\(hours) hr / day"
        }
        return "\(hours) hr \(mins) min / day"
    }
}
