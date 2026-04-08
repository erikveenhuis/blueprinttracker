import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var allSettings: [AppSettings]
    @Environment(\.modelContext) private var modelContext
    @Environment(ProtocolViewModel.self) private var viewModel

    #if DEBUG
    @State private var showLoadConfirm = false
    @State private var showClearConfirm = false
    @State private var feedbackMessage: String?
    #endif

    private var settings: AppSettings {
        allSettings.first ?? AppSettings.fetchOrCreate(in: modelContext)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: Bindable(settings).themePreferenceRawValue) {
                        Text("System").tag(ThemePreference.system.rawValue)
                        Text("Light").tag(ThemePreference.light.rawValue)
                        Text("Dark").tag(ThemePreference.dark.rawValue)
                    }
                }

                Section {
                    notificationToggle
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Receive Duolingo-style reminders to keep your streak alive.")
                }

                if settings.notificationsEnabled {
                    Section("Reminder Times") {
                        morningPicker
                        eveningPicker
                    }
                }

                Section {
                    NavigationLink {
                        StepSelectionView()
                    } label: {
                        HStack {
                            Label("Customize Steps", systemImage: "checklist")
                            Spacer()
                            Text("\(viewModel.activeStepCount) active")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }

                    streakThresholdRow
                } header: {
                    Text("Protocol")
                } footer: {
                    let pct = settings.streakThresholdPercent
                    let needed = Int(ceil(Double(viewModel.activeStepCount) * Double(pct) / 100.0))
                    Text("Complete at least \(needed) of \(viewModel.activeStepCount) steps (\(pct)%) to maintain your streak.")
                }

                Section("About") {
                    aboutLink
                    versionRow
                }

                #if DEBUG
                Section {
                    Button {
                        showLoadConfirm = true
                    } label: {
                        Label("Load Sample Data (4 months)", systemImage: "wand.and.stars")
                    }
                    .confirmationDialog("Load sample data?", isPresented: $showLoadConfirm, titleVisibility: .visible) {
                        Button("Load") {
                            viewModel.generateSampleData()
                            showFeedback("Sample data loaded")
                        }
                    } message: {
                        Text("This will add 4 months of random protocol data. Existing days won't be overwritten.")
                    }

                    Button(role: .destructive) {
                        showClearConfirm = true
                    } label: {
                        Label("Clear Past Logs", systemImage: "trash")
                    }
                    .confirmationDialog("Clear all past logs?", isPresented: $showClearConfirm, titleVisibility: .visible) {
                        Button("Clear", role: .destructive) {
                            viewModel.clearAllLogs()
                            showFeedback("Past logs cleared")
                        }
                    } message: {
                        Text("This will delete all historical data. Today's log will be kept.")
                    }
                } header: {
                    Text("Debug")
                } footer: {
                    Text("Sample data is only available in debug builds and will not appear in release.")
                }
                #endif
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            #if DEBUG
            .overlay(alignment: .bottom) {
                if let message = feedbackMessage {
                    Text(message)
                        .font(.system(.subheadline, design: .rounded).bold())
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 12)
                        .background(.green, in: Capsule())
                        .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 24)
                }
            }
            #endif
        }
    }

    #if DEBUG
    private func showFeedback(_ message: String) {
        withAnimation(.spring(duration: 0.4)) {
            feedbackMessage = message
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation(.easeOut(duration: 0.3)) {
                feedbackMessage = nil
            }
        }
    }
    #endif

    // MARK: - Notification Toggle

    private var notificationToggle: some View {
        Toggle(isOn: Bindable(settings).notificationsEnabled) {
            Label("Enable Notifications", systemImage: "bell.badge.fill")
        }
        .tint(.green)
        .onChange(of: settings.notificationsEnabled) { _, enabled in
            if enabled {
                Task {
                    await NotificationManager.shared.requestPermission()
                    await NotificationManager.shared.rescheduleAll(settings: settings, streak: viewModel.currentStreak, completedSteps: viewModel.completedCount, activeCount: viewModel.activeStepCount)
                }
            } else {
                NotificationManager.shared.cancelAll()
            }
        }
    }

    // MARK: - Time Pickers

    private var morningPicker: some View {
        DatePicker(
            selection: Bindable(settings).morningReminderDate,
            displayedComponents: .hourAndMinute
        ) {
            Label("Morning Reminder", systemImage: "sunrise.fill")
        }
        .onChange(of: settings.morningReminderHour) { _, _ in scheduleUpdate() }
        .onChange(of: settings.morningReminderMinute) { _, _ in scheduleUpdate() }
    }

    private var eveningPicker: some View {
        DatePicker(
            selection: Bindable(settings).eveningReminderDate,
            displayedComponents: .hourAndMinute
        ) {
            Label("Evening Reminder", systemImage: "moon.stars.fill")
        }
        .onChange(of: settings.eveningReminderHour) { _, _ in scheduleUpdate() }
        .onChange(of: settings.eveningReminderMinute) { _, _ in scheduleUpdate() }
    }

    private func scheduleUpdate() {
        Task {
            await NotificationManager.shared.rescheduleAll(settings: settings, streak: viewModel.currentStreak, completedSteps: viewModel.completedCount, activeCount: viewModel.activeStepCount)
        }
    }

    // MARK: - Streak Threshold

    private var streakThresholdRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Streak Threshold", systemImage: "flame.fill")
                Spacer()
                Text("\(settings.streakThresholdPercent)%")
                    .font(.system(.subheadline, design: .rounded).bold())
                    .foregroundStyle(.orange)
            }
            Slider(
                value: Binding(
                    get: { Double(settings.streakThresholdPercent) },
                    set: { settings.streakThresholdPercent = Int($0) }
                ),
                in: 50...100,
                step: 5
            )
            .tint(.orange)
        }
    }

    // MARK: - About

    private var aboutLink: some View {
        Link(destination: URL(string: "https://protocol.bryanjohnson.com")!) {
            Label("Blueprint Protocol", systemImage: "link")
        }
    }

    private var versionRow: some View {
        HStack {
            Label("Version", systemImage: "info.circle")
            Spacer()
            Text("1.0.0")
                .foregroundStyle(.secondary)
        }
    }
}

#Preview {
    SettingsView()
}
