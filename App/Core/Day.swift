import Foundation

/// A day on the calendar, with no time or time zone in it.
nonisolated struct Day: Hashable, Comparable, Sendable {
    let year: Int
    let month: Int
    let day: Int

    init(_ year: Int, _ month: Int, _ day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    /// The day `date` falls on where the phone is.
    init(date: Date) {
        let parts = Self.calendar.dateComponents([.year, .month, .day], from: date)
        self.init(parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
    }

    /// Noon on this day where the phone is, for a date picker.
    var date: Date {
        Self.calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)) ?? .distantPast
    }

    var yearMonth: YearMonth { YearMonth(year: year, month: month) }

    static func < (one: Day, other: Day) -> Bool {
        (one.year, one.month, one.day) < (other.year, other.month, other.day)
    }

    func days(until other: Day) -> Int {
        Self.calendar.dateComponents([.day], from: date, to: other.date).day ?? 0
    }

    /// "28 Dec", with the year when it isn't `today`'s.
    func text(today: Day) -> String {
        switch days(until: today) {
        case 0: "Today"
        case 1: "Yesterday"
        default: short + (year == today.year ? "" : " \(year)")
        }
    }

    /// "28 Dec".
    var short: String { "\(day) \(yearMonth.short)" }

    /// "in 14 days", "tomorrow", "3 days ago".
    func distance(from today: Day) -> String {
        switch today.days(until: self) {
        case 0: "today"
        case 1: "tomorrow"
        case -1: "yesterday"
        case let days where days > 0: "in \(days) days"
        case let days: "\(-days) days ago"
        }
    }

    /// The first such day of a month from this day on: the 5th after 29 Dec is 5 Jan. In a shorter month the 31st is its
    /// last day.
    func next(dayOfMonth: Int) -> Day {
        let this = yearMonth.day(dayOfMonth)
        return this >= self ? this : yearMonth.next.day(dayOfMonth)
    }

    fileprivate static var calendar: Calendar { Calendar(identifier: .gregorian) }
}

nonisolated struct YearMonth: Hashable, Sendable {
    let year: Int
    let month: Int

    private static let names = [
        "January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November",
        "December",
    ]

    var name: String { Self.names[month - 1] }
    var short: String { String(name.prefix(3)) }
    var next: YearMonth { month == 12 ? YearMonth(year: year + 1, month: 1) : YearMonth(year: year, month: month + 1) }

    func day(_ day: Int) -> Day {
        let length = Day.calendar.range(of: .day, in: .month, for: Day(year, month, 1).date)?.count ?? 28
        return Day(year, month, min(max(day, 1), length))
    }
}
