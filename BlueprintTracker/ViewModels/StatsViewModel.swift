import Foundation
import SwiftData

@MainActor
@Observable
final class StatsViewModel {
    let modelContext: ModelContext
    let activeStepIndices: Set<Int>
    let streakThreshold: Double

    private(set) var currentStreak: Int = 0
    private(set) var longestStreak: Int = 0
    private(set) var totalDays: Int = 0
    private(set) var averageCompletion: Double = 0
    private(set) var perStepRates: [Int: Double] = [:]
    private(set) var weeklyData: [(date: Date, percentage: Double)] = []

    init(modelContext: ModelContext, activeStepIndices: Set<Int>, streakThreshold: Double = 0.8) {
        self.modelContext = modelContext
        self.activeStepIndices = activeStepIndices
        self.streakThreshold = streakThreshold
        refresh()
    }

    func refresh() {
        let descriptor = FetchDescriptor<DayLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let logs = (try? modelContext.fetch(descriptor)) ?? []
        let active = activeStepIndices

        currentStreak = StreakCalculator.currentStreak(logs: logs, active: active, threshold: streakThreshold)
        longestStreak = max(StreakCalculator.longestStreak(logs: logs, active: active, threshold: streakThreshold), fetchStreakRecord())
        totalDays = StreakCalculator.totalDaysTracked(logs: logs)
        averageCompletion = StreakCalculator.averageDailyCompletion(logs: logs, active: active)
        perStepRates = StreakCalculator.perStepCompletionRate(logs: logs, active: active)
        weeklyData = StreakCalculator.weeklyCompletionData(logs: logs, active: active)
    }

    private func fetchStreakRecord() -> Int {
        let descriptor = FetchDescriptor<AppSettings>()
        return (try? modelContext.fetch(descriptor).first)?.streakRecord ?? 0
    }
}
