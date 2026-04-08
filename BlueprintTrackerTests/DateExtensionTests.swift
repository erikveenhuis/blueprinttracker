import Testing
import Foundation
@testable import BlueprintTracker

@Suite("Date Extensions")
struct DateExtensionTests {

    @Test("startOfDay normalizes to midnight")
    func startOfDay() {
        let date = Calendar.current.date(bySettingHour: 14, minute: 30, second: 45, of: Date())!
        let start = date.startOfDay
        let comps = Calendar.current.dateComponents([.hour, .minute, .second], from: start)
        #expect(comps.hour == 0)
        #expect(comps.minute == 0)
        #expect(comps.second == 0)
    }

    @Test("isToday returns true for today")
    func isTodayCheck() {
        #expect(Date().isToday)
    }

    @Test("isYesterday returns true for yesterday")
    func isYesterdayCheck() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        #expect(yesterday.isYesterday)
    }

    @Test("daysBetween calculates correctly")
    func daysBetween() {
        let today = Date().startOfDay
        let fiveDaysAgo = today.adding(days: -5)
        #expect(today.daysBetween(fiveDaysAgo) == 5)
        #expect(fiveDaysAgo.daysBetween(today) == 5)
    }

    @Test("adding days works forward and backward")
    func addingDays() {
        let today = Date().startOfDay
        let tomorrow = today.adding(days: 1)
        let yesterday = today.adding(days: -1)
        #expect(today.daysBetween(tomorrow) == 1)
        #expect(today.daysBetween(yesterday) == 1)
    }

    @Test("datesInWeek returns 7 days")
    func weekDates() {
        let dates = Date.datesInWeek(containing: Date())
        #expect(dates.count == 7)
    }

    @Test("datesInMonth returns correct count")
    func monthDates() {
        let dates = Date.datesInMonth(containing: Date())
        #expect(dates.count >= 28)
        #expect(dates.count <= 31)
    }

    @Test("withTime sets hour and minute correctly")
    func withTimeCheck() {
        let date = Date().withTime(hour: 9, minute: 30)
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        #expect(comps.hour == 9)
        #expect(comps.minute == 30)
    }
}
