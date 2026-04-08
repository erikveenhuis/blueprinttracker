import Foundation
import SwiftData

struct StreakCalculator: Sendable {
    static func currentStreak(logs: [DayLog], active: Set<Int>, threshold: Double = 1.0) -> Int {
        let completedDates = logs
            .filter { $0.meetsStreakThreshold(active: active, threshold: threshold) }
            .map { $0.date.startOfDay }
            .sorted(by: >)

        guard !completedDates.isEmpty else { return 0 }

        let today = Date().startOfDay
        let yesterday = today.adding(days: -1)

        guard let mostRecent = completedDates.first,
              mostRecent == today || mostRecent == yesterday else {
            return 0
        }

        var streak = 0
        var expectedDate = mostRecent

        for date in completedDates {
            let dayStart = date.startOfDay
            if dayStart == expectedDate {
                streak += 1
                expectedDate = expectedDate.adding(days: -1)
            } else if dayStart < expectedDate {
                break
            }
        }

        return streak
    }

    static func longestStreak(logs: [DayLog], active: Set<Int>, threshold: Double = 1.0) -> Int {
        let completedDates = Set(
            logs.filter { $0.meetsStreakThreshold(active: active, threshold: threshold) }.map { Calendar.current.startOfDay(for: $0.date) }
        )

        guard !completedDates.isEmpty else { return 0 }

        let sortedDates = completedDates.sorted()
        var longest = 1
        var current = 1

        for i in 1..<sortedDates.count {
            let expected = sortedDates[i - 1].adding(days: 1)
            if Calendar.current.isDate(sortedDates[i], inSameDayAs: expected) {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }

        return longest
    }

    static func totalDaysTracked(logs: [DayLog]) -> Int {
        logs.filter { !$0.completedSteps.isEmpty }.count
    }

    static func averageDailyCompletion(logs: [DayLog], active: Set<Int>) -> Double {
        let tracked = logs.filter { !$0.completedSteps.isEmpty }
        guard !tracked.isEmpty else { return 0 }
        let total = tracked.reduce(0) { $0 + $1.completedCount(active: active) }
        return Double(total) / Double(tracked.count)
    }

    static func perStepCompletionRate(logs: [DayLog], active: Set<Int>) -> [Int: Double] {
        let tracked = logs.filter { !$0.completedSteps.isEmpty }
        guard !tracked.isEmpty else { return [:] }

        var rates: [Int: Double] = [:]
        let count = Double(tracked.count)
        for step in ProtocolStep.activeSteps(for: active) {
            let completions = tracked.filter { $0.isStepCompleted(step.index) }.count
            rates[step.index] = Double(completions) / count
        }
        return rates
    }

    static func weeklyCompletionData(logs: [DayLog], active: Set<Int>, weeks: Int = 4) -> [(date: Date, percentage: Double)] {
        let today = Date().startOfDay
        let startDate = today.adding(days: -(weeks * 7 - 1))

        let logsByDate = Dictionary(grouping: logs) { $0.date.startOfDay }

        return (0..<(weeks * 7)).map { offset in
            let date = startDate.adding(days: offset)
            let log = logsByDate[date]?.first
            let percentage = log?.completionPercentage(active: active) ?? 0
            return (date: date, percentage: percentage)
        }
    }
}
