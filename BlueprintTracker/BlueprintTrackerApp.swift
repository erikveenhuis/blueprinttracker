import SwiftUI
import SwiftData
import UserNotifications

@main
struct BlueprintTrackerApp: App {
    let container: ModelContainer
    @State private var viewModel: ProtocolViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var showOnboarding = false
    private let notificationDelegate = BlueprintNotificationDelegate()

    init() {
        UNUserNotificationCenter.current().delegate = notificationDelegate

        let schema = Schema([DayLog.self, AppSettings.self])
        let groupURL = FileManager.default
            .containerURL(forSecurityApplicationGroupIdentifier: "group.com.blueprinttracker.shared")

        if let groupURL {
            let supportDir = groupURL.appendingPathComponent("Library/Application Support", isDirectory: true)
            try? FileManager.default.createDirectory(at: supportDir, withIntermediateDirectories: true)
        }

        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: groupURL != nil ? .identifier("group.com.blueprinttracker.shared") : .none
        )
        do {
            let container = try ModelContainer(for: schema, configurations: [config])
            self.container = container
        } catch {
            fatalError("Failed to create ModelContainer: \(error.localizedDescription)")
        }
        let context = container.mainContext
        _viewModel = State(initialValue: ProtocolViewModel(modelContext: context))
        _ = AppSettings.fetchOrCreate(in: context)
    }

    var body: some Scene {
        WindowGroup {
            AppRootView(
                showOnboarding: $showOnboarding,
                markOnboardingComplete: markOnboardingComplete
            )
                .environment(viewModel)
                .modelContainer(container)
                .onAppear(perform: handleAppLaunch)
                .onChange(of: scenePhase) { _, newPhase in
                    if newPhase == .active {
                        viewModel.refreshIfNeeded()
                        scheduleNotifications()
                    }
                }
                .sheet(isPresented: $showOnboarding) {
                    OnboardingView {
                        showOnboarding = false
                        markOnboardingComplete()
                    }
                }
                .tint(Color.green)
        }
    }

    private func handleAppLaunch() {
        let settings = AppSettings.fetchOrCreate(in: container.mainContext)
        if !settings.hasCompletedOnboarding { showOnboarding = true }
        scheduleNotifications()
    }

    private func scheduleNotifications() {
        let settings = AppSettings.fetchOrCreate(in: container.mainContext)
        Task {
            await NotificationManager.shared.rescheduleAll(
                settings: settings,
                streak: viewModel.currentStreak,
                completedSteps: viewModel.completedCount,
                activeCount: viewModel.activeStepCount
            )
        }
    }

    private func markOnboardingComplete() {
        let settings = AppSettings.fetchOrCreate(in: container.mainContext)
        settings.hasCompletedOnboarding = true
        do {
            try container.mainContext.save()
        } catch {
            assertionFailure("Failed to save onboarding state: \(error.localizedDescription)")
        }
    }
}

final class BlueprintNotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        switch response.actionIdentifier {
        case NotificationManager.Action.snooze:
            await NotificationManager.shared.scheduleSnoozedReminder(after: 3600)
        default:
            break
        }
    }
}

private struct AppRootView: View {
    @Query private var allSettings: [AppSettings]
    @Binding var showOnboarding: Bool
    let markOnboardingComplete: () -> Void

    private var settings: AppSettings? { allSettings.first }

    private var preferredColorScheme: ColorScheme? {
        guard let settings else { return nil }
        switch settings.themePreference {
        case .system:
            return nil
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }

    var body: some View {
        MainTabView()
            .preferredColorScheme(preferredColorScheme)
    }
}
