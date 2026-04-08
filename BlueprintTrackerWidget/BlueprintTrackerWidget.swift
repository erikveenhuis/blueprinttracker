import WidgetKit
import SwiftUI
import SwiftData

struct BlueprintEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let streak: Int
    let remainingSteps: [String]
}

struct BlueprintTimelineProvider: TimelineProvider {
    let modelContainer: ModelContainer?

    init() {
        let schema = Schema([DayLog.self, AppSettings.self])

        if let groupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.blueprinttracker.shared") {
            let supportDir = groupURL.appendingPathComponent("Library/Application Support", isDirectory: true)
            try? FileManager.default.createDirectory(at: supportDir, withIntermediateDirectories: true)
        }

        let groupConfig = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier("group.com.blueprinttracker.shared")
        )
        if let container = try? ModelContainer(for: schema, configurations: [groupConfig]) {
            modelContainer = container
        } else {
            let fallbackConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            modelContainer = try? ModelContainer(for: schema, configurations: [fallbackConfig])
        }
    }

    private static let defaultEntry = BlueprintEntry(
        date: .now, completedCount: 0, totalCount: 10, streak: 0, remainingSteps: []
    )

    func placeholder(in context: Context) -> BlueprintEntry {
        BlueprintEntry(date: .now, completedCount: 4, totalCount: 10, streak: 7, remainingSteps: ["Exercise", "Shower"])
    }

    func getSnapshot(in context: Context, completion: @escaping @Sendable (BlueprintEntry) -> Void) {
        completion(fetchEntry())
    }

    func getTimeline(in context: Context, completion: @escaping @Sendable (Timeline<BlueprintEntry>) -> Void) {
        let entry = fetchEntry()
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func fetchEntry() -> BlueprintEntry {
        guard let modelContainer else { return Self.defaultEntry }

        let context = ModelContext(modelContainer)
        let today = Date().startOfDay

        let settingsDescriptor = FetchDescriptor<AppSettings>()
        let settings = try? context.fetch(settingsDescriptor).first
        let active = settings?.activeStepIndicesSet ?? ProtocolStep.defaultStepIndices

        let descriptor = FetchDescriptor<DayLog>(sortBy: [SortDescriptor(\.date, order: .reverse)])
        let logs = (try? context.fetch(descriptor)) ?? []

        let todayLog = logs.first { Calendar.current.isDate($0.date, inSameDayAs: today) }
        let completed = todayLog?.completedCount(active: active) ?? 0
        let threshold = settings?.streakThreshold ?? 0.8
        let streak = StreakCalculator.currentStreak(logs: logs, active: active, threshold: threshold)

        let activeSteps = ProtocolStep.activeSteps(for: active)
        let remaining = activeSteps
            .filter { !(todayLog?.isStepCompleted($0.index) ?? false) }
            .map(\.title)

        return BlueprintEntry(
            date: .now,
            completedCount: completed,
            totalCount: active.count,
            streak: streak,
            remainingSteps: remaining
        )
    }
}

@main
struct BlueprintTrackerWidget: Widget {
    let kind = "BlueprintTrackerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BlueprintTimelineProvider()) { entry in
            BlueprintWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Blueprint Tracker")
        .description("Track your daily protocol progress.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
