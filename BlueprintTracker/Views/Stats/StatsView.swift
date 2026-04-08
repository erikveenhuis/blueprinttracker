import SwiftUI
import Charts

struct StatsView: View {
    @Environment(ProtocolViewModel.self) private var protocolVM
    @State private var statsVM: StatsViewModel?

    private struct RefreshKey: Hashable {
        let completedCount: Int
        let activeCount: Int
        let threshold: Double
        let activeIndicesHash: Int
    }

    private var refreshKey: RefreshKey {
        RefreshKey(
            completedCount: protocolVM.completedCount,
            activeCount: protocolVM.activeStepCount,
            threshold: protocolVM.streakThreshold,
            activeIndicesHash: protocolVM.activeStepIndices.hashValue
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let vm = statsVM {
                    VStack(spacing: 24) {
                        streakCards(vm)
                        summaryRow(vm)
                        weeklyTrendChart(vm)
                        completionBarChart(vm)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                } else {
                    ProgressView()
                        .padding(.top, 100)
                }
            }
            .navigationTitle("Stats")
            .navigationBarTitleDisplayMode(.large)
            .task(id: refreshKey) {
                if statsVM == nil {
                    statsVM = StatsViewModel(modelContext: protocolVM.modelContext, activeStepIndices: protocolVM.activeStepIndices, streakThreshold: protocolVM.streakThreshold)
                }
                statsVM?.refresh()
            }
        }
    }

    // MARK: - Streak Cards

    private func streakCards(_ vm: StatsViewModel) -> some View {
        HStack(spacing: 12) {
            streakCard(
                title: "Current",
                value: vm.currentStreak,
                icon: "flame.fill",
                color: .orange,
                isActive: vm.currentStreak > 0
            )

            streakCard(
                title: "Longest",
                value: vm.longestStreak,
                icon: "trophy.fill",
                color: .yellow,
                isActive: vm.longestStreak > 0
            )
        }
    }

    private func streakCard(title: String, value: Int, icon: String, color: Color, isActive: Bool) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(isActive ? color : .secondary)

            Text("\(value)")
                .font(.system(.largeTitle, design: .rounded).bold())
                .contentTransition(.numericText())

            Text(title)
                .font(.system(.caption, design: .rounded).bold())
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isActive ? color.opacity(0.1) : Color(.quaternarySystemFill))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title) streak: \(value) days")
    }

    // MARK: - Summary Row

    private func summaryRow(_ vm: StatsViewModel) -> some View {
        HStack(spacing: 12) {
            summaryItem(title: "Days Tracked", value: "\(vm.totalDays)", icon: "calendar")
            summaryItem(title: "Daily Avg", value: String(format: "%.1f", vm.averageCompletion), icon: "chart.bar.fill")
        }
    }

    private func summaryItem(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.system(.title3, design: .rounded).bold())
                Text(title)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(.quaternarySystemFill))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value)")
    }

    // MARK: - Weekly Trend Chart

    private func weeklyTrendChart(_ vm: StatsViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("4-Week Trend")
                .font(.system(.headline, design: .rounded))

            Chart(vm.weeklyData, id: \.date) { item in
                AreaMark(
                    x: .value("Date", item.date),
                    y: .value("Completion", item.percentage * 100)
                )
                .foregroundStyle(
                    .linearGradient(
                        colors: [.green.opacity(0.3), .green.opacity(0.05)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Date", item.date),
                    y: .value("Completion", item.percentage * 100)
                )
                .foregroundStyle(.green)
                .lineStyle(StrokeStyle(lineWidth: 2))
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                    AxisValueLabel {
                        Text("\(value.as(Int.self) ?? 0)%")
                            .font(.caption2)
                    }
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(Color(.separator).opacity(0.5))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                        .font(.caption2)
                }
            }
            .frame(height: 180)
            .accessibilityLabel("4 week completion trend chart")
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.quaternarySystemFill))
        }
    }

    // MARK: - Per-Step Completion Bar Chart

    private func completionBarChart(_ vm: StatsViewModel) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Step Completion Rates")
                .font(.system(.headline, design: .rounded))

            VStack(spacing: 8) {
                ForEach(protocolVM.activeSteps) { step in
                    let rate = vm.perStepRates[step.index] ?? 0

                    HStack(spacing: 10) {
                        Image(systemName: step.icon)
                            .font(.caption)
                            .foregroundStyle(step.category.color)
                            .frame(width: 20)

                        Text(step.title)
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .frame(width: 100, alignment: .leading)

                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(Color(.tertiarySystemFill))

                                RoundedRectangle(cornerRadius: 3)
                                    .fill(step.category.color)
                                    .frame(width: geo.size.width * rate)
                            }
                        }
                        .frame(height: 8)

                        Text("\(Int(rate * 100))%")
                            .font(.system(.caption2, design: .rounded).bold())
                            .foregroundStyle(.secondary)
                            .frame(width: 36, alignment: .trailing)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(step.title): \(Int(rate * 100)) percent completion rate")
                }
            }
        }
        .padding()
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.quaternarySystemFill))
        }
    }
}

#Preview {
    StatsView()
}
