import Foundation

/// The three numbers on home: spent today, this week and this month (owner, 30 Dec 2026). All three are sums of the same
/// expenses, up to today. At the start of a month the week can be more than the month.
nonisolated struct SpentSums: Equatable, Sendable {
    let today: Money
    let week: Money
    let month: Money

    /// The week's first day is 1 for Sunday to 7 for Saturday, as `Calendar.firstWeekday` has it.
    init(_ expenses: [Expense], today: Day, firstWeekday: Int) {
        let weekStart = today.back((today.weekday - firstWeekday + 7) % 7)
        let known = expenses.filter { $0.date <= today }
        self.today = known.filter { $0.date == today }.map(\.amount).total
        week = known.filter { $0.date >= weekStart }.map(\.amount).total
        month = known.filter { $0.date.yearMonth == today.yearMonth }.map(\.amount).total
    }
}
