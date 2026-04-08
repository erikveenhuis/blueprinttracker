import SwiftUI

enum StepCategory: String, CaseIterable, Codable, Sendable {
    case sleep = "Sleep"
    case morning = "Morning"
    case fitness = "Fitness"
    case nutrition = "Nutrition"
    case skinCare = "Skin Care"
    case recovery = "Recovery"

    var icon: String {
        switch self {
        case .sleep: "moon.stars.fill"
        case .morning: "sunrise.fill"
        case .fitness: "figure.run"
        case .nutrition: "leaf.circle.fill"
        case .skinCare: "sparkles"
        case .recovery: "heart.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .sleep: Color(red: 0.4, green: 0.5, blue: 1.0)
        case .morning: Color(red: 1.0, green: 0.75, blue: 0.3)
        case .fitness: Color(red: 0.3, green: 0.9, blue: 0.5)
        case .nutrition: Color(red: 0.5, green: 0.85, blue: 0.4)
        case .skinCare: Color(red: 0.9, green: 0.6, blue: 0.8)
        case .recovery: Color(red: 0.95, green: 0.45, blue: 0.45)
        }
    }
}
