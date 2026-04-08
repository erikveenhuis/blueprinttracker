import SwiftUI

struct StreakBadgeView: View {
    let streak: Int
    var compact: Bool = false

    var body: some View {
        HStack(spacing: compact ? 4 : 6) {
            Image(systemName: streak > 0 ? "flame.fill" : "flame")
                .font(compact ? .body : .title3)
                .foregroundStyle(streak > 0 ? .orange : .secondary)
                .symbolEffect(.bounce, value: streak)

            Text("\(streak)")
                .font(compact
                    ? .system(.body, design: .rounded).bold()
                    : .system(.title2, design: .rounded).bold()
                )
                .contentTransition(.numericText())
                .foregroundStyle(streak > 0 ? .primary : .secondary)

            if !compact {
                Text(streak == 1 ? "day" : "days")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, compact ? 10 : 14)
        .padding(.vertical, compact ? 6 : 8)
        .background {
            Capsule()
                .fill(streak > 0
                    ? Color.orange.opacity(0.15)
                    : Color(.tertiarySystemFill))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(streak) day streak")
    }
}

#Preview {
    VStack(spacing: 20) {
        StreakBadgeView(streak: 14)
        StreakBadgeView(streak: 0)
        StreakBadgeView(streak: 7, compact: true)
    }
}
