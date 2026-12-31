import Foundation

/// The list under home's three sums (owner, 30 Dec 2026: "show 5 recetn activity in home page?", then "Yes, build it" on
/// the drawing): the five latest spends, with the cards' dues over them while the wallet is open (owner, 31 Dec 2026).
/// The rows need more room than the wallet leaves where the other pages have it (`WalletPlace`), so on home the wallet
/// stands higher, by `lift`, and only by as much as the rows need.
nonisolated struct HomeList: Equatable, Sendable {
    /// How far above its place on the other pages the wallet stands on home.
    let lift: CGFloat
    /// How many rows fit whole under the title.
    let rows: Int

    /// The space over the three sums, and again over the list's title.
    static let gap: CGFloat = 26
    /// The three sums' line: a name in 15 points over a figure in 23.
    static let sums: CGFloat = 52.5
    /// The title's line, in 15 points.
    static let title: CGFloat = 19.5
    static let underTitle: CGFloat = 8
    static let row: CGFloat = 44
    /// The most spends shown.
    static let most = 5
    /// How much of its height the open stack of cards may give up to the lift.
    static let squeeze: CGFloat = 12

    /// From the wallet's bottom edge down to the first row.
    static let head = gap + sums + gap + title + underTitle

    /// `top` is how far down the page the open wallet's top card has to stay: the top row and the air under it.
    /// `bottom` is what stays free at the page's bottom edge, on an iPhone whose screen ends there.
    init(in page: CGSize, place: WalletPlace, top: CGFloat, bottom: CGFloat = 0) {
        let under = page.height - bottom - place.top - place.height
        let most = max(0, place.top - top) + Self.squeeze
        let fit = ((under + most - Self.head) / Self.row + 0.001).rounded(.down)
        rows = min(Self.most, max(0, Int(fit)))
        lift = min(most, max(0, Self.head + CGFloat(rows) * Self.row - under))
    }
}

extension Spending {
    /// The latest expenses up to `today`, newest first, whatever paid: a card, UPI or a bank account. They are the ones
    /// home's three sums add up.
    func latest(_ count: Int, upTo today: Day) -> [Expense] {
        Array(expenses.lazy.filter { $0.date <= today }.prefix(count))
    }
}
