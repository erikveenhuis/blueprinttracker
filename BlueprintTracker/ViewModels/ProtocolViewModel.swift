import Foundation
import SwiftData
import SwiftUI
import WidgetKit

@MainActor
@Observable
final class ProtocolViewModel {
    let modelContext: ModelContext

    private(set) var todayLog: DayLog
    private(set) var allLogs: [DayLog] = []
    private(set) var currentStreak: Int = 0
    private(set) var longestStreak: Int = 0
    private(set) var justCompleted: Bool = false
    private var rescheduleTask: Task<Void, Never>?

    var activeStepIndices: Set<Int> {
        fetchSettings()?.activeStepIndicesSet ?? ProtocolStep.defaultStepIndices
    }

    var activeSteps: [ProtocolStep] {
        ProtocolStep.activeSteps(for: activeStepIndices)
    }

    var activeStepCount: Int { activeStepIndices.count }

    var streakThreshold: Double {
        fetchSettings()?.streakThreshold ?? 0.8
    }

    var activeCategories: [StepCategory] {
        ProtocolStep.categoriesInUse(for: activeStepIndices)
    }

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.todayLog = DayLog(date: Date())
        loadData()
    }

    func loadData() {
        fetchAllLogs()
        todayLog = fetchOrCreateTodayLog()
        recalculateStreaks()
    }

    func toggleStep(_ index: Int) {
        if todayLog.completedSteps.contains(index) {
            todayLog.completedSteps.removeAll { $0 == index }
            todayLog.completedAt = nil
            justCompleted = false
        } else if !todayLog.completedSteps.contains(index) {
            todayLog.completedSteps.append(index)
            if todayLog.isComplete(active: activeStepIndices) {
                todayLog.completedAt = Date()
                justCompleted = true
            }
        }
        save()
        recalculateStreaks()
        rescheduleNotificationsDebounced()
        WidgetCenter.shared.reloadTimelines(ofKind: "BlueprintTrackerWidget")
    }

    private func rescheduleNotificationsDebounced() {
        guard let settings = fetchSettings(), settings.notificationsEnabled else { return }
        rescheduleTask?.cancel()
        let snapshotStreak = currentStreak
        let snapshotCompleted = completedCount
        let snapshotActiveCount = activeStepCount
        let snapshotIsComplete = isComplete
        rescheduleTask = Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            guard !Task.isCancelled else { return }

            if snapshotIsComplete {
                await NotificationManager.shared.handleDayCompletion(streak: snapshotStreak)
            } else {
                await NotificationManager.shared.rescheduleAll(
                    settings: settings,
                    streak: snapshotStreak,
                    completedSteps: snapshotCompleted,
                    activeCount: snapshotActiveCount
                )
            }
        }
    }

    func isStepCompleted(_ index: Int) -> Bool {
        todayLog.isStepCompleted(index)
    }

    var completedCount: Int { todayLog.completedCount(active: activeStepIndices) }
    var isComplete: Bool { todayLog.isComplete(active: activeStepIndices) }

    func activeSteps(for category: StepCategory) -> [ProtocolStep] {
        ProtocolStep.steps(for: category, in: activeStepIndices)
    }

    func refreshIfNeeded() {
        let today = Date().startOfDay
        if !Calendar.current.isDate(todayLog.date, inSameDayAs: today) {
            loadData()
        }
    }

    func log(for date: Date) -> DayLog? {
        allLogs.first { Calendar.current.isDate($0.date, inSameDayAs: date) }
    }

    func dismissCompletion() {
        justCompleted = false
    }

    // MARK: - Private

    private func fetchAllLogs() {
        let descriptor = FetchDescriptor<DayLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        allLogs = (try? modelContext.fetch(descriptor)) ?? []
    }

    private func fetchOrCreateTodayLog() -> DayLog {
        let today = Date().startOfDay
        if let existing = allLogs.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) }) {
            return existing
        }
        let newLog = DayLog(date: today)
        modelContext.insert(newLog)
        save()
        allLogs.insert(newLog, at: 0)
        return newLog
    }

    private func recalculateStreaks() {
        let active = activeStepIndices
        let threshold = streakThreshold
        currentStreak = StreakCalculator.currentStreak(logs: allLogs, active: active, threshold: threshold)
        let computed = StreakCalculator.longestStreak(logs: allLogs, active: active, threshold: threshold)
        longestStreak = max(computed, fetchSettings()?.streakRecord ?? 0)

        if currentStreak > (fetchSettings()?.streakRecord ?? 0) {
            fetchSettings()?.streakRecord = currentStreak
            save()
        }
    }

    func fetchSettings() -> AppSettings? {
        let descriptor = FetchDescriptor<AppSettings>()
        return try? modelContext.fetch(descriptor).first
    }

    private func save() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("SwiftData save failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Sample Data (Debug)

    #if DEBUG
    func generateSampleData(months: Int = 4) {
        let cal = Calendar.current
        let today = Date().startOfDay
        guard let startDate = cal.date(byAdding: .month, value: -months, to: today) else { return }
        let sortedActive = activeStepIndices.sorted()
        let totalActive = sortedActive.count

        // Per-step base probability: routine steps are more consistent, optional ones less so
        var stepWeights: [Int: Double] = [:]
        for (rank, idx) in sortedActive.enumerated() {
            let base = 0.95 - Double(rank) * (0.4 / Double(max(1, totalActive - 1)))
            stepWeights[idx] = max(0.35, base)
        }

        let threshold = streakThreshold
        let recentStreakDays = 7
        let recentCutoff = cal.date(byAdding: .day, value: -recentStreakDays, to: today) ?? today

        var momentum: Double = 0.7
        var current = startDate

        while current < today {
            if log(for: current) == nil {
                let isRecent = current >= recentCutoff
                let isWeekend = cal.isDateInWeekend(current)
                let dayFactor = isWeekend && !isRecent ? momentum * 0.85 : momentum

                var completedSteps: [Int] = []
                for idx in sortedActive {
                    let baseProb = stepWeights[idx] ?? 0.7
                    let prob = isRecent
                        ? max(threshold + 0.05, baseProb * 1.1)
                        : baseProb * dayFactor + Double.random(in: -0.1...0.1)
                    if Double.random(in: 0...1) < prob {
                        completedSteps.append(idx)
                    }
                }

                // Ensure recent days meet the streak threshold
                if isRecent {
                    let needed = Int(ceil(threshold * Double(totalActive)))
                    while completedSteps.count < needed {
                        let missing = sortedActive.filter { !completedSteps.contains($0) }
                        guard let add = missing.randomElement() else { break }
                        completedSteps.append(add)
                    }
                    completedSteps.sort()
                }

                let pct = Double(completedSteps.count) / Double(max(1, totalActive))

                if pct >= 0.8 {
                    momentum = min(1.15, momentum + Double.random(in: 0.02...0.06))
                } else if pct < 0.4 {
                    momentum = max(0.4, momentum - Double.random(in: 0.05...0.15))
                } else {
                    momentum += Double.random(in: -0.03...0.03)
                    momentum = min(max(0.4, momentum), 1.15)
                }

                if !isRecent && Double.random(in: 0...1) < 0.08 {
                    completedSteps = []
                }

                if !completedSteps.isEmpty {
                    let isFullyDone = completedSteps.count == totalActive
                    let log = DayLog(
                        date: current,
                        completedSteps: completedSteps,
                        completedAt: isFullyDone ? current : nil
                    )
                    modelContext.insert(log)
                }
            }
            current = cal.date(byAdding: .day, value: 1, to: current) ?? current.addingTimeInterval(86400)
        }

        save()
        loadData()
    }

    func clearAllLogs() {
        for log in allLogs where !Calendar.current.isDate(log.date, inSameDayAs: Date()) {
            modelContext.delete(log)
        }
        save()
        loadData()
    }
    #endif
}
