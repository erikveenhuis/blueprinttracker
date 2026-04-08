import Testing
import Foundation
@testable import BlueprintTracker

@Suite("Streak Calculator")
struct StreakCalculatorTests {

    private let defaultActive = ProtocolStep.defaultStepIndices

    // MARK: - Helpers

    private func makeLog(daysAgo: Int, complete: Bool) -> DayLog {
        let date = Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!.startOfDay
        let steps = complete ? Array(defaultActive).sorted() : []
        let log = DayLog(date: date, completedSteps: steps)
        if complete { log.completedAt = date }
        return log
    }

    // MARK: - Current Streak

    @Test("Empty logs returns 0 streak")
    func emptyLogs() {
        #expect(StreakCalculator.currentStreak(logs: [], active: defaultActive) == 0)
    }

    @Test("Single completed day today is streak of 1")
    func singleDayToday() {
        let logs = [makeLog(daysAgo: 0, complete: true)]
        #expect(StreakCalculator.currentStreak(logs: logs, active: defaultActive) == 1)
    }

    @Test("Single completed yesterday (not today yet) is streak of 1")
    func singleDayYesterday() {
        let logs = [makeLog(daysAgo: 1, complete: true)]
        #expect(StreakCalculator.currentStreak(logs: logs, active: defaultActive) == 1)
    }

    @Test("Three consecutive days ending today gives streak of 3")
    func threeDayStreak() {
        let logs = [
            makeLog(daysAgo: 0, complete: true),
            makeLog(daysAgo: 1, complete: true),
            makeLog(daysAgo: 2, complete: true),
        ]
        #expect(StreakCalculator.currentStreak(logs: logs, active: defaultActive) == 3)
    }

    @Test("Gap in the middle breaks the streak")
    func gapBreaksStreak() {
        let logs = [
            makeLog(daysAgo: 0, complete: true),
            makeLog(daysAgo: 2, complete: true),
            makeLog(daysAgo: 3, complete: true),
        ]
        #expect(StreakCalculator.currentStreak(logs: logs, active: defaultActive) == 1)
    }

    @Test("Incomplete day does not count toward streak")
    func incompleteDayIgnored() {
        let logs = [
            makeLog(daysAgo: 0, complete: false),
            makeLog(daysAgo: 1, complete: true),
            makeLog(daysAgo: 2, complete: true),
        ]
        let streak = StreakCalculator.currentStreak(logs: logs, active: defaultActive)
        #expect(streak == 2)
    }

    @Test("Old completed day (2+ days ago, nothing recent) gives 0 streak")
    func oldCompletedDayNoStreak() {
        let logs = [makeLog(daysAgo: 5, complete: true)]
        #expect(StreakCalculator.currentStreak(logs: logs, active: defaultActive) == 0)
    }

    // MARK: - Longest Streak

    @Test("Longest streak finds the best run across all history")
    func longestStreakCalculation() {
        let logs = [
            makeLog(daysAgo: 0, complete: true),
            makeLog(daysAgo: 1, complete: true),
            makeLog(daysAgo: 10, complete: true),
            makeLog(daysAgo: 11, complete: true),
            makeLog(daysAgo: 12, complete: true),
            makeLog(daysAgo: 13, complete: true),
        ]
        #expect(StreakCalculator.longestStreak(logs: logs, active: defaultActive) == 4)
    }

    @Test("Longest streak with empty logs is 0")
    func longestStreakEmpty() {
        #expect(StreakCalculator.longestStreak(logs: [], active: defaultActive) == 0)
    }

    // MARK: - Total Days Tracked

    @Test("Total days only counts logs with at least 1 step")
    func totalDaysTracked() {
        let logs = [
            makeLog(daysAgo: 0, complete: true),
            makeLog(daysAgo: 1, complete: false),
            makeLog(daysAgo: 2, complete: true),
        ]
        #expect(StreakCalculator.totalDaysTracked(logs: logs) == 2)
    }

    // MARK: - Average Completion

    @Test("Average completion across mixed days")
    func averageCompletion() {
        let full = makeLog(daysAgo: 0, complete: true)
        let partial = DayLog(date: Date().adding(days: -1), completedSteps: [0, 1, 2])
        let avg = StreakCalculator.averageDailyCompletion(logs: [full, partial], active: defaultActive)
        #expect(avg > 6.0 && avg < 7.0)
    }

    @Test("Average with no tracked days is 0")
    func averageEmpty() {
        #expect(StreakCalculator.averageDailyCompletion(logs: [], active: defaultActive) == 0)
    }

    // MARK: - Per-Step Rates

    @Test("Per-step rates are calculated correctly")
    func perStepRates() {
        let log1 = DayLog(date: Date(), completedSteps: [0, 1, 2])
        let log2 = DayLog(date: Date().adding(days: -1), completedSteps: [0, 1])
        let rates = StreakCalculator.perStepCompletionRate(logs: [log1, log2], active: defaultActive)

        #expect(rates[0] == 1.0)
        #expect(rates[1] == 1.0)
        #expect(rates[2] == 0.5)
        #expect(rates[3] == 0.0)
    }

    // MARK: - Custom active set

    @Test("Streak works with custom active set")
    func customActiveSet() {
        let active: Set<Int> = [0, 1]
        let log1 = DayLog(date: Date().startOfDay, completedSteps: [0, 1])
        let log2 = DayLog(date: Date().adding(days: -1), completedSteps: [0, 1])
        #expect(StreakCalculator.currentStreak(logs: [log1, log2], active: active) == 2)
    }

    // MARK: - Streak Threshold

    @Test("80% threshold counts 8/10 as streak day")
    func thresholdCountsPartialDay() {
        let log1 = DayLog(date: Date().startOfDay, completedSteps: Array(0..<8))
        let log2 = DayLog(date: Date().adding(days: -1), completedSteps: Array(0..<9))
        let streak = StreakCalculator.currentStreak(logs: [log1, log2], active: defaultActive, threshold: 0.8)
        #expect(streak == 2)
    }

    @Test("80% threshold rejects 7/10")
    func thresholdRejectsBelow() {
        let log = DayLog(date: Date().startOfDay, completedSteps: Array(0..<7))
        let streak = StreakCalculator.currentStreak(logs: [log], active: defaultActive, threshold: 0.8)
        #expect(streak == 0)
    }

    @Test("100% threshold requires all steps")
    func fullThresholdRequiresAll() {
        let log = DayLog(date: Date().startOfDay, completedSteps: Array(0..<9))
        #expect(StreakCalculator.currentStreak(logs: [log], active: defaultActive, threshold: 1.0) == 0)
        let fullLog = DayLog(date: Date().startOfDay, completedSteps: Array(0..<10))
        #expect(StreakCalculator.currentStreak(logs: [fullLog], active: defaultActive, threshold: 1.0) == 1)
    }
}
