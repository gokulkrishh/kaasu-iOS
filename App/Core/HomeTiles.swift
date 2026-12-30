import Foundation

/// One of the six figures under net worth on home: what it is, and its total.
nonisolated struct HomeTile: Identifiable, Equatable, Sendable {
    /// In the order they are read, across and then down.
    enum Kind: CaseIterable, Sendable { case cardDues, spent, bank, investments, things, loans }

    let id: Kind
    let name: String
    let figure: Money
    var isEstimate = false
}

nonisolated extension Overview {
    /// Whether a total is an estimate is the ledger's to say.
    var homeTiles: [HomeTile] {
        let lines = Dictionary(uniqueKeysWithValues: ([cardDuesLine] + ledger).map { ($0.id, $0) })
        return HomeTile.Kind.allCases.compactMap { kind in
            let (line, name): (LedgerLine.Kind, String) =
                switch kind {
                case .cardDues: (.cardDues, "Card dues")
                case .spent: (.spent, "Spent in \(spending.shortMonthName)")
                case .bank: (.bank, "Bank")
                case .investments: (.investments, "Invested")
                case .things: (.things, "Things")
                case .loans: (.loans, "Loans")
                }
            return lines[line].map { HomeTile(id: kind, name: name, figure: $0.total, isEstimate: $0.isEstimate) }
        }
    }
}
