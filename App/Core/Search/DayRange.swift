import Foundation

/// Days from one to another, both included. A missing end is open.
nonisolated struct DayRange: Hashable, Sendable {
    var first: Day?
    var last: Day?

    static func only(_ day: Day) -> DayRange { DayRange(first: day, last: day) }
    static func month(_ month: YearMonth) -> DayRange { DayRange(first: month.first, last: month.last) }
    static func year(_ year: Int) -> DayRange { DayRange(first: Day(year, 1, 1), last: Day(year, 12, 31)) }

    func contains(_ day: Day) -> Bool {
        (first.map { $0 <= day } ?? true) && (last.map { day <= $0 } ?? true)
    }

    /// Both as one, when no day is missing between them.
    func joined(with other: DayRange) -> DayRange? {
        guard let first, let last, let otherFirst = other.first, let otherLast = other.last else { return nil }
        guard otherFirst.back(1) <= last, first.back(1) <= otherLast else { return nil }
        return DayRange(first: min(first, otherFirst), last: max(last, otherLast))
    }

    /// "Yesterday", "21 to 27 Dec", "29 Nov to 5 Dec", "November", "2025", "Since 1 Nov". A year is there only when it isn't
    /// today's.
    func text(today: Day) -> String {
        func dated(_ day: Day) -> String { day.year == today.year ? day.short : "\(day.short) \(day.year)" }
        switch (first, last) {
        case (nil, nil): return "Any day"
        case (let first?, nil): return "Since \(dated(first))"
        case (nil, let last?): return "Up to \(dated(last))"
        case (let first?, let last?):
            if first == last { return first.text(today: today) }
            if self == .year(first.year) { return "\(first.year)" }
            if self == .month(first.yearMonth) {
                return first.yearMonth.name + (first.year == today.year ? "" : " \(first.year)")
            }
            if first.yearMonth == last.yearMonth { return "\(first.day) to \(dated(last))" }
            if first.year == last.year { return "\(first.short) to \(dated(last))" }
            return "\(first.short) \(first.year) to \(last.short) \(last.year)"
        }
    }
}

nonisolated extension YearMonth {
    var first: Day { Day(year, month, 1) }
    var last: Day { back(-1).first.back(1) }

    func back(_ months: Int) -> YearMonth {
        let count = year * 12 + month - 1 - months
        return YearMonth(year: count / 12, month: count % 12 + 1)
    }
}
