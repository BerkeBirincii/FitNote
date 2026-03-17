import XCTest
@testable import FitnessTracker

@MainActor
final class DateAndFormattingTests: XCTestCase {
    func testStartOfDayRemovesTimeComponents() {
        let date = DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 17, hour: 18, minute: 45))!
        let normalized = DateHelpers.startOfDay(date)

        XCTAssertEqual(DateHelpers.calendar.component(.hour, from: normalized), 0)
        XCTAssertEqual(DateHelpers.calendar.component(.minute, from: normalized), 0)
    }

    func testMonthGridIncludesAllDaysOfMonth() {
        let date = DateHelpers.calendar.date(from: DateComponents(year: 2024, month: 2, day: 1))!
        let days = DateHelpers.monthDays(for: date, workoutDates: Set<Date>())

        XCTAssertEqual(days.compactMap(\.date).count, 29)
        XCTAssertEqual(days.compactMap(\.date).first, DateHelpers.startOfDay(date))
    }

    func testWeekRangeStartsOnMonday() {
        let date = DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 18))!
        let range = DateHelpers.weekRange(containing: date)

        XCTAssertEqual(DateHelpers.calendar.component(.weekday, from: range.start), 2)
        XCTAssertEqual(DateHelpers.calendar.component(.day, from: range.start), 16)
        XCTAssertEqual(DateHelpers.calendar.component(.day, from: range.end), 22)
    }

    func testDecimalParsingSupportsCommaAndPeriod() {
        XCTAssertEqual(FormatHelpers.parseWeight("12,5"), 12.5)
        XCTAssertEqual(FormatHelpers.parseWeight("12.5"), 12.5)
        XCTAssertEqual(FormatHelpers.parsePositiveInt("8"), 8)
    }
}
