import SwiftUI

/// Under home's three sums (owner, 30 Dec 2026: "show 5 recetn activity in home page?"): the latest spends from every
/// card, UPI and bank account, five where they fit. While the wallet is open the cards' dues stand in their place and not
/// on the leather, where the names ran into the dates (owner, the same day: "Use the space below the card, not in the
/// wallet itself"). The sums stay, and one list fades into the other where it is.
///
/// A spend's row opens nothing: most of them were paid by UPI and have no page. A card's row puts that card down in the
/// wallet, or brings it back up, as its row on the leather did.
struct HomeListView: View {
    /// Newest first, and no more than fit.
    let spends: [Expense]
    let cards: [CreditCard]
    let today: Day
    /// How many rows fit whole.
    let rows: Int
    let isOpen: Bool
    /// The cards put down in the open wallet.
    let tucked: Set<CreditCard.ID>
    let tuck: (CreditCard.ID) -> Void

    /// One list has gone before the other comes.
    private static let fade = 0.15
    /// How much of the cards' rows fades into the page's bottom, where there are more of them than fit.
    private static let softBottom: CGFloat = 22

    var body: some View {
        ZStack(alignment: .top) {
            part("Recent activity", isIn: !isOpen) {
                VStack(spacing: 0) {
                    ForEach(spends) { SpendRow(expense: $0, today: today) }
                }
            }
            part("Card dues", isIn: isOpen) { dues }
        }
        .lineLimit(1)
    }

    private func part<Content: View>(_ title: String, isIn: Bool, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: HomeList.underTitle) {
            Text(title)
                .font(Typeface.medium.font(15))
                .foregroundStyle(Color(.inkSoft))
                .frame(maxWidth: .infinity, minHeight: HomeList.title, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            content()
                .frame(height: CGFloat(rows) * HomeList.row, alignment: .top)
        }
        .opacity(isIn ? 1 : 0)
        .animation(.easeOut(duration: Self.fade).delay(isIn ? Self.fade : 0), value: isIn)
        .allowsHitTesting(isIn)
        .accessibilityHidden(!isIn)
    }

    /// A row for each card. With more cards than rows fit they scroll under the title, and the last in sight fades into
    /// the page's bottom.
    @ViewBuilder private var dues: some View {
        let list = VStack(spacing: 0) {
            ForEach(cards) { card in
                let isTucked = tucked.contains(card.id)
                Button {
                    tuck(card.id)
                } label: {
                    DueRow(card: card, isTucked: isTucked)
                }
                .buttonStyle(.plain)
                .accessibilityHint(isTucked ? "Brings the card back up" : "Puts the card down in the wallet")
            }
        }
        if cards.count > rows {
            ScrollView {
                list
            }
            .scrollIndicators(.hidden)
            .contentMargins(.bottom, Self.softBottom, for: .scrollContent)
            .mask {
                VStack(spacing: 0) {
                    Color.black
                    LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                        .frame(height: Self.softBottom)
                }
            }
        } else {
            list
        }
    }
}

/// One spend on one line: the symbol of its kind as on a card's page, a size smaller, then the shop, the day and the
/// amount. Only the shop's name is cut short.
private struct SpendRow: View {
    let expense: Expense
    let today: Day

    var body: some View {
        HStack(spacing: HomeRow.spacing) {
            Image(systemName: expense.category.symbol)
                .font(.system(size: 14))
                .foregroundStyle(Color(.inkSoft))
                .frame(width: HomeRow.circle, height: HomeRow.circle)
                .background(Color(.card), in: .circle)
                .accessibilityHidden(true)
            Text(verbatim: expense.merchant)
                .font(Typeface.regular.font(14))
                .foregroundStyle(Color(.ink))
            Spacer(minLength: 0)
            Text(verbatim: expense.date.text(today: today))
                .font(Typeface.regular.font(13))
                .foregroundStyle(Color(.inkSoft))
                .layoutPriority(1)
            PrivateText(expense.amount.text)
                .font(Typeface.medium.font(14))
                .foregroundStyle(Color(.ink))
                .frame(minWidth: HomeRow.amount, alignment: .trailing)
                .layoutPriority(1)
        }
        .frame(height: HomeList.row)
        .accessibilityElement(children: .combine)
    }
}

/// One card on one line, on the same grid: its picture, its name and last four digits, the day its bill is due and what
/// is due. Paler while the card is down in the wallet.
private struct DueRow: View {
    let card: CreditCard
    let isTucked: Bool

    var body: some View {
        HStack(spacing: HomeRow.spacing) {
            card.art.picture
                .resizable()
                .frame(width: 28, height: 18)
                .clipShape(.rect(cornerRadius: 3))
                .frame(width: HomeRow.circle, height: HomeRow.circle)
                .accessibilityHidden(true)
            Text("\(name) \(Text(verbatim: card.lastFour))")
                .font(Typeface.regular.font(14))
                .foregroundStyle(Color(.inkSoft))
            Spacer(minLength: 0)
            // An added card has no statement yet.
            if let dueDate = card.dueDate {
                Text(verbatim: dueDate.short)
                    .font(Typeface.regular.font(13))
                    .foregroundStyle(Color(.inkSoft))
                    .layoutPriority(1)
                    .accessibilityLabel("Due \(dueDate.short)")
            }
            PrivateText(card.due?.text ?? "—")
                .font(Typeface.medium.font(14))
                .foregroundStyle(card.due == nil ? Color(.inkSoft) : Color(.ink))
                .frame(minWidth: HomeRow.amount, alignment: .trailing)
                .layoutPriority(1)
        }
        .opacity(isTucked ? 0.4 : 1)
        .frame(height: HomeList.row)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
    }

    private var name: Text {
        Text(verbatim: card.name)
            .font(Typeface.medium.font(14))
            .foregroundStyle(Color(.ink))
    }
}

/// What the two kinds of row share, so a spend and a card line up as one list fades into the other.
private enum HomeRow {
    /// The symbol's circle, and the room a card's picture stands in.
    static let circle: CGFloat = 30
    static let spacing: CGFloat = 12
    /// The least room an amount has, which keeps the days in one column.
    static let amount: CGFloat = 72
}
