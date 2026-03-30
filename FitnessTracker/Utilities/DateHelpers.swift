import Foundation

enum DateHelpers {
    static var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "tr_TR")
        calendar.firstWeekday = 2
        return calendar
    }()

    static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    static func isFuture(_ date: Date) -> Bool {
        startOfDay(date) > startOfDay(Date())
    }

    static func monthTitle(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.calendar = calendar
        formatter.dateFormat = "LLLL yyyy"
        return formatter.string(from: date).capitalized(with: formatter.locale)
    }

    static func shortDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.calendar = calendar
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    static func monthStart(for date: Date) -> Date {
        let components = calendar.dateComponents([.year, .month], from: startOfDay(date))
        return calendar.date(from: components) ?? startOfDay(date)
    }

    static func monthDays(for month: Date, workoutDates: Set<Date>) -> [CalendarDayState] {
        let monthStart = monthStart(for: month)
        guard let dayRange = calendar.range(of: .day, in: .month, for: monthStart) else { return [] }
        let normalizedWorkoutDates = Set(workoutDates.map(startOfDay))

        let firstWeekdayIndex = (calendar.component(.weekday, from: monthStart) - calendar.firstWeekday + 7) % 7
        var items: [CalendarDayState] = (0..<firstWeekdayIndex).map { index in
            CalendarDayState(
                id: "placeholder-\(index)",
                date: nil,
                dayNumber: "",
                isToday: false,
                isFuture: false,
                hasWorkout: false
            )
        }

        for day in dayRange {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: monthStart) else { continue }
            let normalized = startOfDay(date)
            items.append(
                CalendarDayState(
                    id: "day-\(normalized.timeIntervalSinceReferenceDate)",
                    date: normalized,
                    dayNumber: "\(day)",
                    isToday: calendar.isDateInToday(normalized),
                    isFuture: isFuture(normalized),
                    hasWorkout: normalizedWorkoutDates.contains(normalized)
                )
            )
        }
        return items
    }

    static func monthDate(byAdding months: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: months, to: monthStart(for: date)) ?? date
    }

    static func weekRange(containing date: Date) -> DateRange {
        let normalized = startOfDay(date)
        let weekday = calendar.component(.weekday, from: normalized)
        let delta = (weekday - calendar.firstWeekday + 7) % 7
        let start = calendar.date(byAdding: .day, value: -delta, to: normalized) ?? normalized
        let end = calendar.date(byAdding: .day, value: 6, to: start) ?? start
        return DateRange(start: startOfDay(start), end: startOfDay(end))
    }

    static func monthRange(containing date: Date) -> DateRange {
        let start = monthStart(for: date)
        let end = calendar.date(byAdding: DateComponents(month: 1, day: -1), to: start) ?? start
        return DateRange(start: start, end: startOfDay(end))
    }

    static func range(for period: AnalyticsPeriod, referenceDate: Date) -> DateRange {
        switch period {
        case .allTime:
            DateRange(start: .distantPast, end: startOfDay(Date()))
        case .weekly:
            weekRange(containing: referenceDate)
        case .monthly:
            monthRange(containing: referenceDate)
        }
    }

    static func previousReferenceDate(for period: AnalyticsPeriod, from referenceDate: Date) -> Date {
        switch period {
        case .allTime:
            return referenceDate
        case .weekly:
            return calendar.date(byAdding: .day, value: -7, to: referenceDate) ?? referenceDate
        case .monthly:
            let anchor = monthStart(for: referenceDate)
            return calendar.date(byAdding: .month, value: -1, to: anchor) ?? anchor
        }
    }

    static func nextReferenceDate(for period: AnalyticsPeriod, from referenceDate: Date) -> Date {
        switch period {
        case .allTime:
            return referenceDate
        case .weekly:
            return calendar.date(byAdding: .day, value: 7, to: referenceDate) ?? referenceDate
        case .monthly:
            let anchor = monthStart(for: referenceDate)
            return calendar.date(byAdding: .month, value: 1, to: anchor) ?? anchor
        }
    }

    static func canNavigateForward(period: AnalyticsPeriod, from referenceDate: Date) -> Bool {
        if period == .allTime {
            return false
        }

        let next = nextReferenceDate(for: period, from: referenceDate)
        let nextRange = range(for: period, referenceDate: next)
        return nextRange.start <= startOfDay(Date())
    }

    static func contains(_ date: Date, in range: DateRange) -> Bool {
        let normalized = startOfDay(date)
        return normalized >= range.start && normalized <= range.end
    }

    static func weekdaySymbols() -> [String] {
        ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
    }
}
