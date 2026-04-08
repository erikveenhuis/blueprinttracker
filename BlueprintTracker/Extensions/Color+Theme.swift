import SwiftUI

extension Color {
    static let blueprintGreen = Color.green
    static let blueprintNavy = Color(red: 0.04, green: 0.09, blue: 0.16)
    static let blueprintDarkCard = Color.white.opacity(0.03)
    static let blueprintBorder = Color.white.opacity(0.08)
}

extension ShapeStyle where Self == Color {
    static var cardBackground: Color { .white.opacity(0.03) }
}
