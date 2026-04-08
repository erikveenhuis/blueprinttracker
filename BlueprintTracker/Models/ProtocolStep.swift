import Foundation

struct ProtocolStep: Identifiable, Sendable {
    let index: Int
    let title: String
    let category: StepCategory
    let icon: String

    var id: Int { index }

    static let allAvailableSteps: [ProtocolStep] = [
        // Sleep (0-5)
        ProtocolStep(index: 0, title: "Identify as a professional sleeper", category: .sleep, icon: "bed.double.fill"),
        ProtocolStep(index: 1, title: "Have a peaceful sleep environment", category: .sleep, icon: "moon.fill"),
        ProtocolStep(index: 2, title: "Go to bed at the same time every night", category: .sleep, icon: "clock.fill"),
        ProtocolStep(index: 3, title: "Wake up at the same time every day", category: .sleep, icon: "alarm.fill"),
        ProtocolStep(index: 10, title: "Wind-down routine (30-60 min before bed)", category: .sleep, icon: "book.fill"),
        ProtocolStep(index: 11, title: "Screens off 60 min before bed", category: .sleep, icon: "iphone.slash"),

        // Morning (4-6, 15)
        ProtocolStep(index: 4, title: "Oral hygiene: Floss, brush, tongue scraper", category: .morning, icon: "mouth.fill"),
        ProtocolStep(index: 5, title: "Get natural morning light", category: .morning, icon: "sun.max.fill"),
        ProtocolStep(index: 6, title: "Breath work or meditation", category: .morning, icon: "wind"),
        ProtocolStep(index: 15, title: "Morning supplement stack", category: .morning, icon: "pills.fill"),

        // Fitness (7-9, 16)
        ProtocolStep(index: 7, title: "Pre-workout nutrition", category: .fitness, icon: "leaf.fill"),
        ProtocolStep(index: 8, title: "Exercise", category: .fitness, icon: "figure.run"),
        ProtocolStep(index: 9, title: "Shower", category: .fitness, icon: "drop.fill"),
        ProtocolStep(index: 16, title: "Post-meal walks", category: .fitness, icon: "figure.walk"),

        // Nutrition (12-14)
        ProtocolStep(index: 12, title: "Final meal 4+ hours before bed", category: .nutrition, icon: "fork.knife"),
        ProtocolStep(index: 13, title: "Eat nutrient-dense meals", category: .nutrition, icon: "carrot.fill"),
        ProtocolStep(index: 14, title: "Stay hydrated (mineralized water)", category: .nutrition, icon: "waterbottle.fill"),

        // Skin Care (17-18)
        ProtocolStep(index: 17, title: "AM skin care (cleanser, serum, moisturizer)", category: .skinCare, icon: "face.smiling.inverse"),
        ProtocolStep(index: 18, title: "PM skin care routine", category: .skinCare, icon: "moon.haze.fill"),

        // Recovery (19-20)
        ProtocolStep(index: 19, title: "Sauna session", category: .recovery, icon: "thermometer.high"),
        ProtocolStep(index: 20, title: "Red/NIR light therapy", category: .recovery, icon: "lightbulb.max.fill"),
    ]

    static let defaultStepIndices: Set<Int> = Set(0...9)

    static func step(for index: Int) -> ProtocolStep? {
        allAvailableSteps.first { $0.index == index }
    }

    static func steps(for category: StepCategory, in activeIndices: Set<Int>) -> [ProtocolStep] {
        allAvailableSteps.filter { $0.category == category && activeIndices.contains($0.index) }
    }

    static func activeSteps(for indices: Set<Int>) -> [ProtocolStep] {
        allAvailableSteps.filter { indices.contains($0.index) }
    }

    static func categoriesInUse(for indices: Set<Int>) -> [StepCategory] {
        let activeCategories = Set(activeSteps(for: indices).map(\.category))
        return StepCategory.allCases.filter { activeCategories.contains($0) }
    }
}
