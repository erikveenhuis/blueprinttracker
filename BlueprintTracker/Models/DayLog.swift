import Foundation
import SwiftData

@Model
final class DayLog {
    @Attribute(.unique) var date: Date
    var completedSteps: [Int]
    var completedAt: Date?

    init(date: Date, completedSteps: [Int] = [], completedAt: Date? = nil) {
        self.date = date.startOfDay
        self.completedSteps = completedSteps
        self.completedAt = completedAt
    }

    var uniqueCompletedSteps: Set<Int> { Set(completedSteps) }

    func completedCount(active: Set<Int>) -> Int {
        uniqueCompletedSteps.intersection(active).count
    }

    func isComplete(active: Set<Int>) -> Bool {
        completedCount(active: active) >= active.count
    }

    func meetsStreakThreshold(active: Set<Int>, threshold: Double) -> Bool {
        completionPercentage(active: active) >= threshold
    }

    func completionPercentage(active: Set<Int>) -> Double {
        guard !active.isEmpty else { return 0 }
        return min(1.0, Double(completedCount(active: active)) / Double(active.count))
    }

    func isStepCompleted(_ index: Int) -> Bool {
        completedSteps.contains(index)
    }
}
