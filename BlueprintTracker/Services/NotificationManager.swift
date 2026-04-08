import Foundation
import UserNotifications

@MainActor
final class NotificationManager {
    static let shared = NotificationManager()

    static let morningID = "blueprint.morning"
    static let middayID = "blueprint.midday"
    static let eveningID = "blueprint.evening"
    static let streakRiskID = "blueprint.streak-risk"
    static let milestonePrefix = "blueprint.milestone."
    static let snoozePrefix = "blueprint.snooze."
    static let categoryID = "blueprint.reminder"

    enum Action {
        static let open = "OPEN"
        static let snooze = "SNOOZE"
    }

    private init() {}

    // MARK: - Permission

    func requestPermission() async {
        let center = UNUserNotificationCenter.current()
        _ = try? await center.requestAuthorization(options: [.alert, .badge, .sound])
        await registerCategories()
    }

    private func registerCategories() async {
        let openAction = UNNotificationAction(identifier: Action.open, title: "Open App", options: .foreground)
        let snoozeAction = UNNotificationAction(identifier: Action.snooze, title: "Snooze 1 Hour", options: [])
        let category = UNNotificationCategory(
            identifier: Self.categoryID,
            actions: [openAction, snoozeAction],
            intentIdentifiers: []
        )
        UNUserNotificationCenter.current().setNotificationCategories([category])
    }

    // MARK: - Public API

    func rescheduleAll(settings: AppSettings, streak: Int, completedSteps: Int, activeCount: Int) async {
        guard settings.notificationsEnabled else {
            cancelAll()
            return
        }

        cancelAll()

        await scheduleMorningReminder(
            hour: settings.morningReminderHour,
            minute: settings.morningReminderMinute,
            streak: streak
        )

        if completedSteps < activeCount / 2 {
            await scheduleMiddayNudge(completedCount: completedSteps, activeCount: activeCount)
        }

        if completedSteps < activeCount {
            await scheduleEveningPush(
                hour: settings.eveningReminderHour,
                minute: settings.eveningReminderMinute,
                remaining: activeCount - completedSteps,
                streak: streak
            )

            if streak > 0 {
                await scheduleStreakAtRisk(streak: streak)
            }
        }
    }

    func handleDayCompletion(streak: Int) async {
        cancelAll()

        if Self.milestones.contains(streak) {
            await scheduleMilestoneNotification(streak: streak)
        }
    }

    func cancelAll() {
        Task {
            await cancelBlueprintPendingRequests()
        }
    }

    func cancelBlueprintPendingRequests() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let idsToRemove = pending
            .map(\.identifier)
            .filter { id in
                id == Self.morningID ||
                id == Self.middayID ||
                id == Self.eveningID ||
                id == Self.streakRiskID ||
                id.hasPrefix(Self.milestonePrefix) ||
                id.hasPrefix(Self.snoozePrefix)
            }
        if !idsToRemove.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: idsToRemove)
        }
    }

    func scheduleSnoozedReminder(after seconds: TimeInterval = 3600) async {
        let content = UNMutableNotificationContent()
        content.title = "Quick reminder"
        content.body = "Pick one step and keep your day moving."
        content.sound = .default
        content.categoryIdentifier = Self.categoryID
        content.interruptionLevel = .timeSensitive

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(60, seconds), repeats: false)
        let identifier = "\(Self.snoozePrefix)\(Int(Date().timeIntervalSince1970))"
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Individual Schedulers

    private func scheduleMorningReminder(hour: Int, minute: Int, streak: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Good morning!"
        content.body = Self.morningMessage(streak: streak)
        content.sound = .default
        content.categoryIdentifier = Self.categoryID
        content.interruptionLevel = .active

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)

        let request = UNNotificationRequest(identifier: Self.morningID, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func scheduleMiddayNudge(completedCount: Int, activeCount: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Keep going!"
        content.body = "You've done \(completedCount)/\(activeCount) steps. Keep the momentum going!"
        content.sound = .default
        content.categoryIdentifier = Self.categoryID
        content.interruptionLevel = .active

        var components = DateComponents()
        components.hour = 13
        components.minute = 0
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: Self.middayID, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func scheduleEveningPush(hour: Int, minute: Int, remaining: Int, streak: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Don't forget!"
        content.body = Self.eveningMessage(remaining: remaining, streak: streak)
        content.sound = .default
        content.categoryIdentifier = Self.categoryID
        content.interruptionLevel = .timeSensitive

        var components = DateComponents()
        components.hour = hour
        components.minute = minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: Self.eveningID, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func scheduleStreakAtRisk(streak: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Streak at risk!"
        content.body = "Your \(streak)-day streak ends at midnight! There's still time."
        content.sound = .default
        content.categoryIdentifier = Self.categoryID
        content.interruptionLevel = .timeSensitive

        var components = DateComponents()
        components.hour = 22
        components.minute = 30
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: Self.streakRiskID, content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    private func scheduleMilestoneNotification(streak: Int) async {
        let content = UNMutableNotificationContent()
        content.title = "Milestone!"
        content.body = Self.milestoneMessage(streak: streak)
        content.sound = .default
        content.interruptionLevel = .active

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 2, repeats: false)
        let request = UNNotificationRequest(identifier: "\(Self.milestonePrefix)\(streak)", content: content, trigger: trigger)
        try? await UNUserNotificationCenter.current().add(request)
    }

    // MARK: - Message Templates

    private static let milestones: Set<Int> = [3, 7, 14, 21, 30, 60, 90, 100, 150, 200, 365]

    private static func morningMessage(streak: Int) -> String {
        let messages: [String]
        if streak == 0 {
            messages = [
                "Your Blueprint protocol is waiting. Start fresh today!",
                "A new day, a new opportunity. Let's build a streak!",
                "Today is day 1. Your future self will thank you.",
            ]
        } else if streak < 7 {
            messages = [
                "Day \(streak + 1) starts now. Let's keep it going!",
                "You're on a \(streak)-day streak. Don't stop now!",
                "\(streak) days strong. Make it \(streak + 1)!",
            ]
        } else {
            messages = [
                "\(streak) days and counting! Your consistency is inspiring.",
                "Day \(streak + 1) of your Blueprint journey. You're unstoppable!",
                "\(streak)-day streak! You're becoming the protocol.",
            ]
        }
        return messages.randomElement() ?? messages[0]
    }

    private static func eveningMessage(remaining: Int, streak: Int) -> String {
        if streak > 0 {
            return "Still \(remaining) steps left today. Don't let your \(streak)-day streak slip!"
        }
        return "You still have \(remaining) steps to complete. Finish strong!"
    }

    private static func milestoneMessage(streak: Int) -> String {
        switch streak {
        case 3: return "3-day streak! You're building momentum."
        case 7: return "One full week! You're forming a real habit."
        case 14: return "Two weeks strong! This is becoming second nature."
        case 21: return "21 days — they say it takes this long to form a habit. You did it!"
        case 30: return "One month of Blueprint! You're a protocol machine."
        case 60: return "60 days! Two months of unwavering commitment."
        case 90: return "90 days! A full quarter of consistency. Legendary."
        case 100: return "Triple digits! 100 days of Blueprint protocol. Incredible."
        default: return "You're on a \(streak)-day streak! Keep building the habit."
        }
    }
}
