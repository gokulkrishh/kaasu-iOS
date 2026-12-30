import Foundation

/// The expenses on one card, and what its page can do with them: search, sort and filter.
nonisolated struct CardHistory: Sendable {
    enum Sort: String, CaseIterable, Sendable {
        case newest = "Newest"
        case oldest = "Oldest"
        case highest = "Highest"
        case lowest = "Lowest"
    }

    /// Newest first.
    let expenses: [Expense]

    init(expenses: [Expense]) {
        self.expenses = Self.sorted(expenses) { $0.date > $1.date }
    }

    /// Only those this card has, in the app's usual order.
    var categories: [Category] {
        let used = Set(expenses.map(\.category))
        return Category.allCases.filter(used.contains)
    }

    /// Each word typed has to be in the merchant or the category. Nil shows every category.
    /// With a `filter`, which is what the words were read as, the words themselves aren't looked for.
    func shown(
        search typed: String = "", as filter: SpendFilter? = nil, sort: Sort = .newest, only category: Category? = nil
    ) -> [Expense] {
        let words = filter == nil ? typed.split(whereSeparator: \.isWhitespace) : []
        let found = expenses.filter { expense in
            (category == nil || expense.category == category) && (filter?.matches(expense) ?? true)
                && words.allSatisfy { word in
                    "\(expense.merchant) \(expense.category.rawValue)"
                        .range(of: word, options: [.caseInsensitive, .diacriticInsensitive]) != nil
                }
        }
        return switch sort {
        case .newest: found
        case .oldest: Self.sorted(found) { $0.date < $1.date }
        case .highest: Self.sorted(found) { $0.amount.minorUnits > $1.amount.minorUnits }
        case .lowest: Self.sorted(found) { $0.amount.minorUnits < $1.amount.minorUnits }
        }
    }

    /// What the page lists together. Nil is for a list that isn't by month.
    struct Group: Identifiable, Sendable {
        let month: YearMonth?
        let expenses: [Expense]

        var id: YearMonth? { month }

        /// The month's name, with its year only when that isn't today's.
        func title(today: Day) -> String? {
            month.map { $0.year == today.year ? $0.name : "\($0.name) \($0.year)" }
        }
    }

    /// The shown expenses by month, in the order they are sorted (owner, 30 Dec 2026). By amount they are one list, so the
    /// largest or the smallest of all comes first. A month with nothing to show isn't there.
    func groups(
        search typed: String = "", as filter: SpendFilter? = nil, sort: Sort = .newest, only category: Category? = nil
    ) -> [Group] {
        let expenses = shown(search: typed, as: filter, sort: sort, only: category)
        guard !expenses.isEmpty else { return [] }
        switch sort {
        case .highest, .lowest: return [Group(month: nil, expenses: expenses)]
        case .newest, .oldest:
            var months: [YearMonth] = []
            for expense in expenses where months.last != expense.date.yearMonth {
                months.append(expense.date.yearMonth)
            }
            return months.map { month in Group(month: month, expenses: expenses.filter { $0.date.yearMonth == month }) }
        }
    }

    /// How much of a group shows: a month's first 5, and a button for the rest (owner, 30 Dec 2026). Nil shows all of it: a
    /// search and a filter show every match, and by amount it is one whole list.
    static func fold(_ group: Group, isOpen: Bool, search typed: String, only category: Category?) -> Fold? {
        guard group.month != nil, category == nil, typed.allSatisfy(\.isWhitespace) else { return nil }
        return Fold(count: group.expenses.count, isOpen: isOpen, limit: 5)
    }

    /// Those that tie keep the order they came in, which Swift's own sort doesn't promise.
    private static func sorted(_ expenses: [Expense], by isBefore: (Expense, Expense) -> Bool) -> [Expense] {
        expenses.enumerated().sorted { one, other in
            if isBefore(one.element, other.element) { return true }
            if isBefore(other.element, one.element) { return false }
            return one.offset < other.offset
        }
        .map(\.element)
    }
}
