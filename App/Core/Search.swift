import Foundation

nonisolated struct SearchResult: Sendable {
    var cards: [CreditCard] = []
    var expenses: [Expense] = []

    var isEmpty: Bool { cards.isEmpty && expenses.isEmpty }
    var countText: String { expenses.count == 1 ? "1 expense" : "\(expenses.count) expenses" }
    var total: Money { expenses.map(\.amount).total }
}

nonisolated extension Overview {
    /// Cards by name, and expenses by shop, category, what paid, or month. Each word typed has to match.
    func search(_ typed: String) -> SearchResult {
        let words = typed.split(separator: " ")
        guard !words.isEmpty else { return SearchResult() }
        func matches(_ text: String) -> Bool {
            words.allSatisfy { text.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }
        return SearchResult(
            cards: cards.filter { matches("\($0.bank) \($0.name) \($0.lastFour)") },
            expenses: spending.expenses.filter {
                matches("\($0.merchant) \($0.note(today: today)) \($0.date.short) \($0.date.yearMonth.name)")
            })
    }
}
