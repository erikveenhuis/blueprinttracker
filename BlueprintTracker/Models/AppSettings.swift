import Foundation
import SwiftData

enum ThemePreference: Int, Codable, CaseIterable, Identifiable {
    case system = 0
    case light = 1
    case dark = 2

    var id: Int { rawValue }
}

@Model
final class AppSettings {
    var singletonID: String?
    var morningReminderHour: Int
    var morningReminderMinute: Int
    var eveningReminderHour: Int
    var eveningReminderMinute: Int
    var notificationsEnabled: Bool
    var streakRecord: Int
    var hasCompletedOnboarding: Bool
    var enabledStepIndices: [Int]
    var streakThresholdPercent: Int
    var themePreferenceRawValue: Int = ThemePreference.system.rawValue

    init(
        singletonID: String? = AppSettings.defaultSingletonID,
        morningReminderHour: Int = 7,
        morningReminderMinute: Int = 0,
        eveningReminderHour: Int = 21,
        eveningReminderMinute: Int = 0,
        notificationsEnabled: Bool = true,
        streakRecord: Int = 0,
        hasCompletedOnboarding: Bool = false,
        enabledStepIndices: [Int] = Array(ProtocolStep.defaultStepIndices).sorted(),
        streakThresholdPercent: Int = 80,
        themePreferenceRawValue: Int = ThemePreference.system.rawValue
    ) {
        self.singletonID = singletonID
        self.morningReminderHour = morningReminderHour
        self.morningReminderMinute = morningReminderMinute
        self.eveningReminderHour = eveningReminderHour
        self.eveningReminderMinute = eveningReminderMinute
        self.notificationsEnabled = notificationsEnabled
        self.streakRecord = streakRecord
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.enabledStepIndices = enabledStepIndices
        self.streakThresholdPercent = streakThresholdPercent
        self.themePreferenceRawValue = themePreferenceRawValue
    }

    static let defaultSingletonID = "app-settings"

    @MainActor
    static func fetchOrCreate(in context: ModelContext) -> AppSettings {
        normalizeSingleton(in: context)

        let descriptor = FetchDescriptor<AppSettings>()
        let all = (try? context.fetch(descriptor)) ?? []
        if let existing = all.first {
            if existing.singletonID == nil { existing.singletonID = defaultSingletonID }
            return existing
        }

        let created = AppSettings(singletonID: defaultSingletonID)
        context.insert(created)
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to save AppSettings: \(error.localizedDescription)")
        }
        return created
    }

    @MainActor
    static func normalizeSingleton(in context: ModelContext) {
        let descriptor = FetchDescriptor<AppSettings>()
        guard let all = try? context.fetch(descriptor), !all.isEmpty else { return }

        // Keep the first row, delete the rest (historical bug could create duplicates).
        let primary = all[0]
        if primary.singletonID == nil { primary.singletonID = defaultSingletonID }

        if all.count > 1 {
            for extra in all.dropFirst() {
                context.delete(extra)
            }
        }
        do {
            try context.save()
        } catch {
            assertionFailure("Failed to normalize AppSettings: \(error.localizedDescription)")
        }
    }

    var themePreference: ThemePreference {
        get { ThemePreference(rawValue: themePreferenceRawValue) ?? .system }
        set { themePreferenceRawValue = newValue.rawValue }
    }

    var streakThreshold: Double {
        Double(streakThresholdPercent) / 100.0
    }

    var activeStepIndicesSet: Set<Int> {
        let s = Set(enabledStepIndices)
        return s.isEmpty ? ProtocolStep.defaultStepIndices : s
    }

    var morningReminderDate: Date {
        get {
            Date().withTime(hour: morningReminderHour, minute: morningReminderMinute)
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            morningReminderHour = components.hour ?? 7
            morningReminderMinute = components.minute ?? 0
        }
    }

    var eveningReminderDate: Date {
        get {
            Date().withTime(hour: eveningReminderHour, minute: eveningReminderMinute)
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            eveningReminderHour = components.hour ?? 21
            eveningReminderMinute = components.minute ?? 0
        }
    }
}
