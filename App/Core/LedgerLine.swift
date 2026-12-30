import Foundation

/// One line of the main page's ledger: a name and a total, which open into the items behind them and a note on where
/// the figures came from (owner, 30 Dec 2026).
nonisolated struct LedgerLine: Identifiable, Sendable {
    enum Kind: String, Sendable { case cardDues, bank, spent, investments, things, loans }

    struct Item: Identifiable, Sendable {
        let id: String
        let name: String
        /// The day of an expense, or when a card is due.
        var detail: String?
        let amount: Money
        var isEstimate = false
    }

    let id: Kind
    let title: String
    let total: Money
    var isEstimate = false
    let items: [Item]
    var note: String?
    /// The note names an amount, so it is hidden with the rest.
    var noteShowsAmount = false
}

/// What each line says about where its figures came from. The one under spending is worked out (`Spending.comparison`).
nonisolated struct LedgerNotes: Sendable {
    struct Note: Sendable {
        let text: String
        /// In a few words, for the home screen's one line. It never names an amount.
        let short: String
        var showsAmount = false
    }

    let bank: Note
    let investments: Note
    let things: Note
    let loans: Note
}

nonisolated extension Overview {
    /// The page shows the latest few expenses.
    private static let latest = 5

    /// The five lines, in the page's order.
    var ledger: [LedgerLine] {
        [
            LedgerLine(
                id: .bank, title: "Bank", total: banksTotal, isEstimate: banks.contains(where: \.isEstimate),
                items: banks.map {
                    .init(id: $0.id, name: $0.name, amount: $0.balance, isEstimate: $0.isEstimate)
                },
                note: notes.bank.text, noteShowsAmount: notes.bank.showsAmount),
            LedgerLine(
                id: .spent, title: "Spent in \(spending.monthName)", total: spending.thisMonth,
                items: spending.expenses.filter { $0.date.yearMonth == today.yearMonth }.prefix(Self.latest).map {
                    .init(id: $0.id, name: $0.merchant, detail: $0.date.text(today: today), amount: $0.amount)
                },
                note: spending.comparison.map { $0 + "." }, noteShowsAmount: true),
            line(.investments, "Investments", investments, notes.investments),
            line(.things, "Things you own", things, notes.things),
            line(.loans, "Loans", loans, notes.loans),
        ]
    }

    /// What the wallet's leather says, for the largest text sizes, where the leather's own words don't grow.
    var cardDuesLine: LedgerLine {
        LedgerLine(
            id: .cardDues, title: "Card dues", total: cardDues,
            items: cards.compactMap { card in
                guard let due = card.due, let dueDate = card.dueDate else { return nil }
                return .init(id: card.id, name: card.name, detail: "Due \(dueDate.short)", amount: due)
            })
    }

    private func line(
        _ kind: LedgerLine.Kind, _ title: String, _ holdings: [Holding], _ note: LedgerNotes.Note
    ) -> LedgerLine {
        LedgerLine(
            id: kind, title: title, total: holdings.map(\.value).total,
            isEstimate: holdings.contains(where: \.isEstimate),
            items: holdings.map { .init(id: $0.id, name: $0.name, amount: $0.value, isEstimate: $0.isEstimate) },
            note: note.text, noteShowsAmount: note.showsAmount)
    }
}
