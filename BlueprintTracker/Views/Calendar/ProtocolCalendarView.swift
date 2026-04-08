import SwiftUI

private struct SelectedDay: Identifiable {
    let date: Date
    var id: TimeInterval { date.timeIntervalSince1970 }
}

struct ProtocolCalendarView: View {
    @Environment(ProtocolViewModel.self) private var viewModel
    @State private var selectedDay: SelectedDay?
    @State private var pageOffset: Int = 0
    @State private var viewMode: CalendarMode = .month
    @State private var anchorDate = Date().startOfDay

    private let pageRange = -24...0

    enum CalendarMode: String, CaseIterable {
        case week = "Week"
        case month = "Month"
    }

    private func dateForOffset(_ offset: Int) -> Date {
        let unit: Calendar.Component = viewMode == .week ? .weekOfYear : .month
        return Calendar.current.date(byAdding: unit, value: offset, to: anchorDate) ?? anchorDate
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                modePicker
                    .padding(.horizontal)

                monthNavigation
                    .padding(.horizontal)

                TabView(selection: $pageOffset) {
                    ForEach(Array(pageRange), id: \.self) { offset in
                        ScrollView {
                            let period = dateForOffset(offset)
                            if viewMode == .week {
                                weekGridView(for: period)
                            } else {
                                monthHeatmapView(for: period)
                            }
                        }
                        .tag(offset)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .navigationTitle("Calendar")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                let today = Date().startOfDay
                if anchorDate != today {
                    anchorDate = today
                    pageOffset = 0
                }
            }
            .onChange(of: viewMode) { _, _ in
                pageOffset = 0
            }
            .sheet(item: $selectedDay) { day in
                DayDetailSheet(date: day.date, log: viewModel.log(for: day.date), activeStepIndices: viewModel.activeStepIndices)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    // MARK: - Mode Picker

    private var modePicker: some View {
        Picker("View", selection: $viewMode) {
            ForEach(CalendarMode.allCases, id: \.self) { mode in
                Text(mode.rawValue).tag(mode)
            }
        }
        .pickerStyle(.segmented)
    }

    // MARK: - Month Navigation

    private var monthNavigation: some View {
        HStack {
            Button {
                withAnimation {
                    pageOffset -= 1
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.body.bold())
            }
            .disabled(pageOffset <= pageRange.lowerBound)

            Spacer()

            Text(headerTitle(for: dateForOffset(pageOffset)))
                .font(.system(.headline, design: .rounded))
                .contentTransition(.numericText())
                .animation(.easeInOut(duration: 0.2), value: pageOffset)

            Spacer()

            Button {
                withAnimation {
                    pageOffset += 1
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.body.bold())
            }
            .disabled(pageOffset >= pageRange.upperBound)
        }
    }

    private func headerTitle(for date: Date) -> String {
        if viewMode == .week {
            let week = Date.datesInWeek(containing: date)
            guard let first = week.first, let last = week.last else { return date.monthYearString }
            let fmt = DateFormatter()
            fmt.dateFormat = "MMM d"
            return "\(fmt.string(from: first)) – \(fmt.string(from: last))"
        }
        return date.monthYearString
    }

    // MARK: - Week Grid (PDF-style)

    private func weekGridView(for period: Date) -> some View {
        let weekDates = Date.datesInWeek(containing: period)

        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                Color.clear
                    .frame(width: 120, height: 1)
                    .accessibilityHidden(true)

                ForEach(weekDates, id: \.self) { date in
                    VStack(spacing: 2) {
                        Text(date.shortWeekday)
                            .font(.system(.caption2, design: .rounded).bold())
                        Text("\(date.dayOfMonth)")
                            .font(.system(.caption, design: .rounded))
                    }
                    .foregroundStyle(date.isToday ? .green : .secondary)
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.bottom, 8)

            Divider().opacity(0.3)

            let steps = viewModel.activeSteps
            ForEach(Array(steps.enumerated()), id: \.element.id) { idx, step in
                HStack(spacing: 0) {
                    Text(step.title)
                        .font(.system(.caption2, design: .rounded))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .frame(width: 120, alignment: .leading)

                    ForEach(weekDates, id: \.self) { date in
                        let log = viewModel.log(for: date)
                        let completed = log?.isStepCompleted(step.index) ?? false

                        Button {
                            selectedDay = SelectedDay(date: date)
                        } label: {
                            Circle()
                                .fill(completed ? step.category.color : Color(.tertiarySystemFill))
                                .frame(width: 18, height: 18)
                                .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(step.title), \(date.shortWeekday) \(date.dayOfMonth)")
                        .accessibilityValue(completed ? "completed" : "not completed")
                    }
                }
                .padding(.vertical, 2)

                if idx < steps.count - 1 {
                    Divider().opacity(0.1)
                }
            }
        }
        .padding()
        .padding(.horizontal)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.quaternarySystemFill))
                .padding(.horizontal)
        }
    }

    // MARK: - Month Heatmap

    private func monthHeatmapView(for period: Date) -> some View {
        let monthDates = Date.datesInMonth(containing: period)
        let calendar = Calendar.current
        let firstWeekday = calendar.component(.weekday, from: monthDates.first ?? Date())
        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7

        let weekdayLabels = Self.orderedWeekdaySymbols()

        return VStack(spacing: 8) {
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(weekdayLabels, id: \.self) { day in
                    Text(day)
                        .font(.system(.caption2, design: .rounded).bold())
                        .foregroundStyle(.secondary)
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
                ForEach(0..<offset, id: \.self) { _ in
                    Color.clear.frame(height: 44)
                }

                ForEach(monthDates, id: \.self) { date in
                    let log = viewModel.log(for: date)
                    let percentage = log?.completionPercentage(active: viewModel.activeStepIndices) ?? 0
                    let isFuture = date > Date()

                    Button {
                        if !isFuture { selectedDay = SelectedDay(date: date) }
                    } label: {
                        VStack(spacing: 2) {
                            Text("\(date.dayOfMonth)")
                                .font(.system(.caption, design: .rounded).bold())
                                .foregroundStyle(date.isToday ? Color.green : (isFuture ? Color.gray.opacity(0.3) : Color.primary))

                            RoundedRectangle(cornerRadius: 3)
                                .fill(heatmapColor(for: percentage, isFuture: isFuture))
                                .frame(height: 6)
                        }
                        .frame(height: 44)
                        .background {
                            if date.isToday {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .stroke(Color.green, lineWidth: 1.5)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isFuture)
                    .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .accessibilityValue("\(Int(percentage * 100)) percent completed")
                }
            }

            HStack(spacing: 4) {
                Spacer()
                Text("Less")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)

                ForEach([0.0, 0.25, 0.5, 0.75, 1.0], id: \.self) { level in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(heatmapColor(for: level, isFuture: false))
                        .frame(width: 12, height: 12)
                }

                Text("More")
                    .font(.system(.caption2, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)
        }
        .padding()
        .padding(.horizontal)
        .background {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.quaternarySystemFill))
                .padding(.horizontal)
        }
    }

    private static func orderedWeekdaySymbols() -> [String] {
        let calendar = Calendar.current
        let symbols = calendar.shortWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...]) + Array(symbols[..<first])
    }

    private func heatmapColor(for percentage: Double, isFuture: Bool) -> Color {
        if isFuture { return Color(.quaternarySystemFill) }
        if percentage == 0 { return Color(.tertiarySystemFill) }
        return Color.green.opacity(0.2 + percentage * 0.8)
    }
}

#Preview {
    ProtocolCalendarView()
}
