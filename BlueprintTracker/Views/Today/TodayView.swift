import SwiftUI

struct TodayView: View {
    @Environment(ProtocolViewModel.self) private var viewModel

    var body: some View {
        NavigationStack {
            ZStack {
                ScrollView {
                    VStack(spacing: 24) {
                        headerSection
                        stepsSection
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }

                if viewModel.justCompleted {
                    CompletionBannerView(streak: viewModel.currentStreak) {
                        viewModel.dismissCompletion()
                    }
                    .transition(.opacity)
                }
            }
            .navigationTitle("Blueprint")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    StreakBadgeView(streak: viewModel.currentStreak, compact: true)
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)

                Text(greetingText)
                    .font(.system(.title3, design: .rounded).bold())
            }

            Spacer()

            ProgressRingView(
                completed: viewModel.completedCount,
                total: viewModel.activeStepCount,
                size: 64
            )
        }
        .padding(.top, 8)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning" }
        if hour < 17 { return "Good afternoon" }
        return "Good evening"
    }

    // MARK: - Steps

    private var stepsSection: some View {
        VStack(spacing: 20) {
            ForEach(viewModel.activeCategories, id: \.self) { category in
                let steps = viewModel.activeSteps(for: category)
                if !steps.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        categoryHeader(category, steps: steps)

                        VStack(spacing: 6) {
                            ForEach(steps) { step in
                                StepRowView(
                                    step: step,
                                    isCompleted: viewModel.isStepCompleted(step.index)
                                ) {
                                    viewModel.toggleStep(step.index)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    private func categoryHeader(_ category: StepCategory, steps: [ProtocolStep]) -> some View {
        HStack(spacing: 8) {
            Image(systemName: category.icon)
                .font(.system(.caption, design: .rounded).weight(.semibold))
                .foregroundStyle(category.color)

            Text(category.rawValue)
                .font(.system(.subheadline, design: .rounded).bold())
                .foregroundStyle(category.color)

            let completed = steps.filter { viewModel.isStepCompleted($0.index) }.count
            Text("\(completed)/\(steps.count)")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)

            Spacer()
        }
        .padding(.leading, 4)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TodayView()
}
