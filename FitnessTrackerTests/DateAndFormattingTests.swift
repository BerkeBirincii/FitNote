import XCTest
@testable import FitnessTracker

@MainActor
final class DateAndFormattingTests: XCTestCase {
    func testStartOfDayRemovesTimeComponents() throws {
        let date = try XCTUnwrap(
            DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 17, hour: 18, minute: 45))
        )
        let normalized = DateHelpers.startOfDay(date)

        XCTAssertEqual(DateHelpers.calendar.component(.hour, from: normalized), 0)
        XCTAssertEqual(DateHelpers.calendar.component(.minute, from: normalized), 0)
    }

    func testMonthGridIncludesAllDaysOfMonth() throws {
        let date = try XCTUnwrap(DateHelpers.calendar.date(from: DateComponents(year: 2024, month: 2, day: 1)))
        let days = DateHelpers.monthDays(for: date, workoutDates: Set<Date>())

        XCTAssertEqual(days.compactMap(\.date).count, 29)
        XCTAssertEqual(days.compactMap(\.date).first, DateHelpers.startOfDay(date))
    }

    func testWeekRangeStartsOnMonday() throws {
        let originalCalendar = DateHelpers.calendar
        defer { DateHelpers.calendar = originalCalendar }

        var pinnedCalendar = Calendar(identifier: .gregorian)
        pinnedCalendar.locale = Locale(identifier: "tr_TR")
        pinnedCalendar.timeZone = TimeZone(secondsFromGMT: 0) ?? pinnedCalendar.timeZone
        pinnedCalendar.firstWeekday = 2
        DateHelpers.calendar = pinnedCalendar

        let date = try XCTUnwrap(DateHelpers.calendar.date(from: DateComponents(year: 2026, month: 3, day: 18)))
        let range = DateHelpers.weekRange(containing: date)

        XCTAssertEqual(pinnedCalendar.component(.weekday, from: range.start), 2)
        XCTAssertEqual(pinnedCalendar.component(.day, from: range.start), 16)
        XCTAssertEqual(pinnedCalendar.component(.day, from: range.end), 22)
    }

    func testDecimalParsingSupportsCommaAndPeriod() {
        XCTAssertEqual(FormatHelpers.parseWeight("12,5"), 12.5)
        XCTAssertEqual(FormatHelpers.parseWeight("12.5"), 12.5)
        XCTAssertEqual(FormatHelpers.parsePositiveInt("8"), 8)
    }
}
