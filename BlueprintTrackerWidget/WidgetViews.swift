import SwiftUI
import WidgetKit

struct BlueprintWidgetView: View {
    let entry: BlueprintEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallWidget
        case .systemMedium:
            mediumWidget
        default:
            smallWidget
        }
    }

    // MARK: - Small Widget

    private var smallWidget: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: entry.streak > 0 ? "flame.fill" : "flame")
                    .foregroundStyle(entry.streak > 0 ? .orange : .secondary)
                Text("\(entry.streak)")
                    .font(.system(.title3, design: .rounded).bold())
                Spacer()
            }

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.15), lineWidth: 6)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(entry.completedCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    Text("/\(entry.totalCount)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 60, height: 60)

            if entry.completedCount == entry.totalCount {
                Text("Complete!")
                    .font(.system(.caption, design: .rounded).bold())
                    .foregroundStyle(.green)
            } else {
                Text("\(entry.totalCount - entry.completedCount) left")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }

    // MARK: - Medium Widget

    private var mediumWidget: some View {
        HStack(spacing: 16) {
            VStack(spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: entry.streak > 0 ? "flame.fill" : "flame")
                        .foregroundStyle(entry.streak > 0 ? .orange : .secondary)
                    Text("\(entry.streak)")
                        .font(.system(.headline, design: .rounded).bold())
                }

                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.15), lineWidth: 5)

                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .rotationEffect(.degrees(-90))

                    VStack(spacing: 0) {
                        Text("\(entry.completedCount)")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                        Text("/\(entry.totalCount)")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 56, height: 56)
            }
            .frame(width: 80)

            VStack(alignment: .leading, spacing: 4) {
                if entry.remainingSteps.isEmpty {
                    Label("All done today!", systemImage: "checkmark.seal.fill")
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(.green)
                } else {
                    Text("Remaining")
                        .font(.system(.caption2, design: .rounded).bold())
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)

                    ForEach(entry.remainingSteps.prefix(4), id: \.self) { step in
                        HStack(spacing: 6) {
                            Image(systemName: "circle")
                                .font(.system(size: 8))
                                .foregroundStyle(.secondary)
                            Text(step)
                                .font(.system(.caption, design: .rounded))
                                .lineLimit(1)
                        }
                    }

                    if entry.remainingSteps.count > 4 {
                        Text("+\(entry.remainingSteps.count - 4) more")
                            .font(.system(.caption2, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()
        }
        .padding()
    }

    private var progress: Double {
        guard entry.totalCount > 0 else { return 0 }
        return Double(entry.completedCount) / Double(entry.totalCount)
    }
}

#Preview(as: .systemSmall) {
    BlueprintTrackerWidget()
} timeline: {
    BlueprintEntry(date: .now, completedCount: 6, totalCount: 10, streak: 14, remainingSteps: ["Exercise", "Shower", "Breath work", "Morning light"])
}

#Preview(as: .systemMedium) {
    BlueprintTrackerWidget()
} timeline: {
    BlueprintEntry(date: .now, completedCount: 6, totalCount: 10, streak: 14, remainingSteps: ["Exercise", "Shower", "Breath work", "Morning light"])
}
