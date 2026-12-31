import Foundation

/// One page of the home screen's caption: a figure, and a line that starts with what it is.
nonisolated struct HomePage: Identifiable, Equatable, Sendable {
    /// In the order a swipe goes through them.
    enum Kind: Int, CaseIterable, Sendable { case netWorth, cardDues, spent, bank, investments, things, loans }

    /// The line in parts, so an amount in it can be hidden and stand out from the words.
    struct Line: Equatable, Sendable {
        let start: String
        /// Whether the amount went up or down. Nil when it is only an amount.
        var isUp: Bool?
        var amount: Money?
        var end = ""

        var text: String {
            let trend = isUp.map { $0 ? "up " : "down " } ?? ""
            return start + trend + (amount?.text ?? "") + end
        }
    }

    let id: Kind
    let figure: Money
    var isEstimate = false
    let line: Line
}

nonisolated extension Overview {
    /// The seven pages, in order. The totals are the ledger's, which lists them in an order of its own.
    var homePages: [HomePage] {
        let pages =
            [
                HomePage(
                    id: .netWorth, figure: netWorth, isEstimate: true,
                    line: .init(
                        start: "Net worth ", isUp: changeThisMonth.minorUnits >= 0,
                        amount: Money(minorUnits: abs(changeThisMonth.minorUnits)), end: " this month")),
                HomePage(
                    id: .cardDues, figure: cardDues,
                    line: .init(
                        start: "Card dues" + (cards.compactMap(\.dueDate).min().map { ", next on \($0.short)" } ?? ""))
                ),
            ] + ledger.compactMap(page)
        return pages.sorted { $0.id.rawValue < $1.id.rawValue }
    }

    private func page(_ line: LedgerLine) -> HomePage? {
        let kind: HomePage.Kind
        let words: HomePage.Line
        switch line.id {
        case .cardDues: return nil
        case .spent: (kind, words) = (.spent, spentLine)
        case .bank: (kind, words) = (.bank, .init(start: "Bank, \(notes.bank.short)"))
        case .investments: (kind, words) = (.investments, .init(start: "Investments, \(notes.investments.short)"))
        case .things: (kind, words) = (.things, .init(start: "Things you own, \(notes.things.short)"))
        case .loans: (kind, words) = (.loans, .init(start: "Loans, \(notes.loans.short)"))
        }
        return HomePage(id: kind, figure: line.total, isEstimate: line.isEstimate, line: words)
    }

    /// "Spent in December, ₹5,780 below November".
    private var spentLine: HomePage.Line {
        let start = "Spent in \(spending.monthName)"
        guard spending.months.count > 1 else { return .init(start: start) }
        let previous = spending.months[spending.months.count - 2]
        let difference = spending.thisMonth.minorUnits - previous.spent.minorUnits
        guard difference != 0 else { return .init(start: "\(start), the same as \(previous.month.name)") }
        return .init(
            start: start + ", ", amount: Money(minorUnits: abs(difference)),
            end: " \(difference < 0 ? "below" : "above") \(previous.month.name)")
    }
}

/// Which page the caption is on. It follows the wallet: open, it says what is due, and closed again it goes back,
/// unless the owner has changed the page meanwhile.
nonisolated struct HomeCaption: Equatable, Sendable {
    private(set) var page = HomePage.Kind.netWorth
    /// The way the last change went, for the roll of the figures.
    private(set) var wentBack = false
    private var left: HomePage.Kind?

    private static let all = HomePage.Kind.allCases
    private var place: Int { Self.all.firstIndex(of: page) ?? 0 }

    /// A swipe stops at either end.
    mutating func swipe(forward: Bool) {
        let next = place + (forward ? 1 : -1)
        guard Self.all.indices.contains(next) else { return }
        left = nil
        go(to: Self.all[next])
    }

    /// A tap goes on, and round to the first again.
    mutating func tap() {
        left = nil
        wentBack = false
        page = Self.all[(place + 1) % Self.all.count]
    }

    mutating func walletChanged(isOpen: Bool) {
        if isOpen {
            guard page != .cardDues else { return }
            left = page
            go(to: .cardDues)
        } else if let left {
            self.left = nil
            go(to: left)
        }
    }

    private mutating func go(to next: HomePage.Kind) {
        wentBack = (Self.all.firstIndex(of: next) ?? 0) < place
        page = next
    }
}
