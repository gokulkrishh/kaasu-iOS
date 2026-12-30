import Foundation

/// The expenses on one card, and what its page can do with them: search, sort and filter.
nonisolated struct CardHistory: Sendable {
    enum Sort: String, CaseIterable, Sendable {
        case newest = "Newest first"
        case oldest = "Oldest first"
        case largest = "Largest first"
        case smallest = "Smallest first"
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
    func shown(search typed: String = "", sort: Sort = .newest, only category: Category? = nil) -> [Expense] {
        let words = typed.split(whereSeparator: \.isWhitespace)
        let found = expenses.filter { expense in
            (category == nil || expense.category == category)
                && words.allSatisfy { word in
                    "\(expense.merchant) \(expense.category.rawValue)"
                        .range(of: word, options: [.caseInsensitive, .diacriticInsensitive]) != nil
                }
        }
        return switch sort {
        case .newest: found
        case .oldest: Self.sorted(found) { $0.date < $1.date }
        case .largest: Self.sorted(found) { $0.amount.minorUnits > $1.amount.minorUnits }
        case .smallest: Self.sorted(found) { $0.amount.minorUnits < $1.amount.minorUnits }
        }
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
