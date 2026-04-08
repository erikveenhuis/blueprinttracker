import SwiftUI
import SwiftData
import WidgetKit

struct StepSelectionView: View {
    @Query private var allSettings: [AppSettings]
    @Environment(\.modelContext) private var modelContext
    @Environment(ProtocolViewModel.self) private var viewModel

    private var settings: AppSettings {
        allSettings.first ?? AppSettings.fetchOrCreate(in: modelContext)
    }

    private var enabledIndices: Set<Int> {
        settings.activeStepIndicesSet
    }

    var body: some View {
        List {
            ForEach(StepCategory.allCases, id: \.self) { category in
                let stepsInCategory = ProtocolStep.allAvailableSteps.filter { $0.category == category }
                if !stepsInCategory.isEmpty {
                    Section {
                        ForEach(stepsInCategory) { step in
                            stepToggleRow(step)
                        }
                    } header: {
                        HStack(spacing: 6) {
                            Image(systemName: category.icon)
                                .foregroundStyle(category.color)
                            Text(category.rawValue)
                        }
                    }
                }
            }

            Section {
                Button {
                    settings.enabledStepIndices = Array(ProtocolStep.defaultStepIndices).sorted()
                    saveAndRefresh()
                } label: {
                    Label("Reset to Defaults", systemImage: "arrow.counterclockwise")
                }

                Button {
                    settings.enabledStepIndices = ProtocolStep.allAvailableSteps.map(\.index)
                    saveAndRefresh()
                } label: {
                    Label("Enable All", systemImage: "checkmark.circle")
                }
            }
        }
        .navigationTitle("Customize Steps")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func stepToggleRow(_ step: ProtocolStep) -> some View {
        let isEnabled = enabledIndices.contains(step.index)
        return Toggle(isOn: Binding(
            get: { isEnabled },
            set: { newValue in
                var indices = Set(settings.enabledStepIndices)
                if newValue {
                    indices.insert(step.index)
                } else if indices.count > 1 {
                    indices.remove(step.index)
                }
                settings.enabledStepIndices = indices.sorted()
                saveAndRefresh()
            }
        )) {
            HStack(spacing: 10) {
                Image(systemName: step.icon)
                    .font(.body)
                    .foregroundStyle(step.category.color)
                    .frame(width: 28)

                Text(step.title)
                    .font(.system(.subheadline, design: .rounded))
            }
        }
        .tint(.green)
    }

    private func saveAndRefresh() {
        do {
            try modelContext.save()
        } catch {
            assertionFailure("Failed to save step selection: \(error.localizedDescription)")
        }
        viewModel.loadData()
        WidgetCenter.shared.reloadTimelines(ofKind: "BlueprintTrackerWidget")
        Task {
            let settings = AppSettings.fetchOrCreate(in: modelContext)
            await NotificationManager.shared.rescheduleAll(
                settings: settings,
                streak: viewModel.currentStreak,
                completedSteps: viewModel.completedCount,
                activeCount: viewModel.activeStepCount
            )
        }
    }
}

#Preview {
    NavigationStack {
        StepSelectionView()
    }
}
