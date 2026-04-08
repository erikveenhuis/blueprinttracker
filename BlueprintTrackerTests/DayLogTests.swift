import Testing
import Foundation
@testable import BlueprintTracker

@Suite("DayLog Model")
struct DayLogTests {

    private let defaultActive = ProtocolStep.defaultStepIndices

    @Test("New DayLog has no completed steps")
    func newLogIsEmpty() {
        let log = DayLog(date: Date())
        #expect(log.completedSteps.isEmpty)
        #expect(log.completedCount(active: defaultActive) == 0)
        #expect(!log.isComplete(active: defaultActive))
        #expect(log.completedAt == nil)
        #expect(log.completionPercentage(active: defaultActive) == 0)
    }

    @Test("Date is normalized to start of day")
    func dateNormalized() {
        let afternoon = Calendar.current.date(bySettingHour: 15, minute: 30, second: 0, of: Date())!
        let log = DayLog(date: afternoon)
        let components = Calendar.current.dateComponents([.hour, .minute, .second], from: log.date)
        #expect(components.hour == 0)
        #expect(components.minute == 0)
        #expect(components.second == 0)
    }

    @Test("Completion percentage is correct")
    func completionPercentage() {
        let log = DayLog(date: Date(), completedSteps: [0, 1, 2, 3, 4])
        #expect(log.completionPercentage(active: defaultActive) == 0.5)
    }

    @Test("isComplete is true when all active steps are done")
    func allStepsComplete() {
        let log = DayLog(date: Date(), completedSteps: Array(0..<10))
        #expect(log.isComplete(active: defaultActive))
        #expect(log.completedCount(active: defaultActive) == 10)
    }

    @Test("Completion counts only active steps")
    func completionCountsActiveOnly() {
        let active: Set<Int> = [0, 1, 2]
        let log = DayLog(date: Date(), completedSteps: [0, 1, 2, 5, 8])
        #expect(log.completedCount(active: active) == 3)
        #expect(log.isComplete(active: active))
        #expect(log.completionPercentage(active: active) == 1.0)
    }

    @Test("isStepCompleted checks correctly")
    func stepCompletedCheck() {
        let log = DayLog(date: Date(), completedSteps: [0, 3, 7])
        #expect(log.isStepCompleted(0))
        #expect(!log.isStepCompleted(1))
        #expect(log.isStepCompleted(3))
        #expect(log.isStepCompleted(7))
        #expect(!log.isStepCompleted(9))
    }
}
