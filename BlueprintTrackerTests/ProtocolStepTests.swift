import Testing
@testable import BlueprintTracker

@Suite("Protocol Steps")
struct ProtocolStepTests {

    private let allIndices = Set(ProtocolStep.allAvailableSteps.map(\.index))

    @Test("Default steps are the original 10")
    func defaultSteps() {
        #expect(ProtocolStep.defaultStepIndices.count == 10)
        #expect(ProtocolStep.defaultStepIndices == Set(0...9))
    }

    @Test("All available steps have unique indices")
    func uniqueIndices() {
        let indices = ProtocolStep.allAvailableSteps.map(\.index)
        #expect(Set(indices).count == indices.count)
    }

    @Test("Default sleep category has 4 steps")
    func sleepSteps() {
        #expect(ProtocolStep.steps(for: .sleep, in: ProtocolStep.defaultStepIndices).count == 4)
    }

    @Test("Default morning category has 3 steps")
    func morningSteps() {
        #expect(ProtocolStep.steps(for: .morning, in: ProtocolStep.defaultStepIndices).count == 3)
    }

    @Test("Default fitness category has 3 steps")
    func fitnessSteps() {
        #expect(ProtocolStep.steps(for: .fitness, in: ProtocolStep.defaultStepIndices).count == 3)
    }

    @Test("Active steps filters correctly")
    func activeStepsFiltering() {
        let subset: Set<Int> = [0, 1, 8]
        let active = ProtocolStep.activeSteps(for: subset)
        #expect(active.count == 3)
        #expect(Set(active.map(\.index)) == subset)
    }

    @Test("Every step has a non-empty title and icon")
    func stepMetadata() {
        for step in ProtocolStep.allAvailableSteps {
            #expect(!step.title.isEmpty)
            #expect(!step.icon.isEmpty)
        }
    }

    @Test("categoriesInUse returns only relevant categories")
    func categoriesInUse() {
        let sleepOnly = Set(ProtocolStep.allAvailableSteps.filter { $0.category == .sleep }.map(\.index))
        let cats = ProtocolStep.categoriesInUse(for: sleepOnly)
        #expect(cats == [.sleep])
    }
}
