import SwiftUI

struct DayDetailSheet: View {
    let date: Date
    let log: DayLog?
    let activeStepIndices: Set<Int>

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerView
                    stepsList
                }
                .padding()
            }
            .navigationTitle(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                let count = log?.completedCount(active: activeStepIndices) ?? 0
                Text("\(count)/\(activeStepIndices.count) steps")
                    .font(.system(.title2, design: .rounded).bold())

                if let log, log.isComplete(active: activeStepIndices), let completedAt = log.completedAt {
                    Text("Completed at \(completedAt.formatted(date: .omitted, time: .shortened))")
                        .font(.system(.caption, design: .rounded))
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            ProgressRingView(
                completed: log?.completedCount(active: activeStepIndices) ?? 0,
                total: activeStepIndices.count,
                size: 56
            )
        }
    }

    private var stepsList: some View {
        VStack(spacing: 4) {
            ForEach(ProtocolStep.activeSteps(for: activeStepIndices)) { step in
                let completed = log?.isStepCompleted(step.index) ?? false
                HStack(spacing: 12) {
                    Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(completed ? step.category.color : .secondary.opacity(0.4))
                        .font(.body)

                    Text(step.title)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(completed ? .primary : .secondary)
                        .strikethrough(completed, color: .secondary.opacity(0.3))

                    Spacer()
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(step.title), \(completed ? "completed" : "not completed")")
            }
        }
    }
}

#Preview {
    DayDetailSheet(date: Date(), log: nil, activeStepIndices: ProtocolStep.defaultStepIndices)
}
