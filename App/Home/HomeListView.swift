import SwiftUI

/// Under home's three sums (owner, 30 Dec 2026: "show 5 recetn activity in home page?"): the latest spends from every
/// card, UPI and bank account, five where they fit. While the wallet is open the cards' dues are here too, and not on the
/// leather, where the names ran into the dates (owner, the same day: "Use the space below the card, not in the wallet
/// itself"). They stand over the spends, which stay in sight (owner, 31 Dec 2026, on a picture of the open wallet). The
/// two don't fit together, so the open wallet's list scrolls, and runs off the bottom of the screen as a list does.
///
/// A spend's row opens nothing: most of them were paid by UPI and have no page. A card's row puts that card down in the
/// wallet, or brings it back up, as its row on the leather did.
struct HomeListView: View {
    /// Newest first, and no more than fit under the closed wallet.
    let spends: [Expense]
    let cards: [CreditCard]
    let today: Day
    let isOpen: Bool
    /// The cards put down in the open wallet.
    let tucked: Set<CreditCard.ID>
    /// The home indicator's part of the screen, under the page. The list runs into it.
    let indicator: CGFloat
    /// What stays free under the last row on an iPhone whose screen ends at the page's bottom edge.
    let air: CGFloat
    let tuck: (CreditCard.ID) -> Void

    /// The dues are in the list. It follows the wallet, a moment later where the list first goes back to its top.
    @State private var showsDues = false
    /// What the wallet last asked for, for a change that waits.
    @State private var wantsDues = false
    @State private var place = ScrollPosition(edge: .top)
    /// The list is away from its top.
    @State private var isScrolled = false
    /// A row is partly under the list's top edge, which fades there. Between the dues and the spends nothing is, and the
    /// list ends there: with the fade on, the spends' title lost its upper half (seen on the Mac, 31 Dec 2026).
    @State private var cutsTop = false
    /// How tall the dues are, with their title.
    @State private var duesHeight: CGFloat = 0
    /// With Reduce Motion the list is out of sight while it changes.
    @State private var isBetween = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Between the cards' dues and the spends: less than over the list, so on the owner's iPhone the first spend is
    /// whole under three cards.
    private static let between: CGFloat = 16
    /// How much of the list's top fades, once a row is under it.
    private static let softTop: CGFloat = 14
    /// The spends make room for the dues, and close over where they were.
    private static let move = Animation.smooth(duration: 0.4)

    /// How long the spends wait before they close over the dues.
    private static let duesGo = 0.1

    /// The dues come once the spends' title has passed the last of them, and are gone before the spends are back: the
    /// title crossed a row that was still fading for a tenth of a second (seen on the Mac, 31 Dec 2026).
    private static let dues = AnyTransition.asymmetric(
        insertion: .opacity.animation(.easeOut(duration: 0.2).delay(0.25)),
        removal: .opacity.animation(.easeOut(duration: 0.12)))

    var body: some View {
        // Where the top edge is between the two parts, how far the list is down.
        let gap = duesHeight - 1...duesHeight + Self.between + 1
        return ScrollView {
            lists.opacity(isBetween ? 0 : 1)
        }
        .scrollPosition($place)
        // Closed, everything fits, and nothing on the page scrolls.
        .scrollDisabled(!showsDues)
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .contentMargins(.bottom, indicator + air, for: .scrollContent)
        .onScrollGeometryChange(for: Bool.self) {
            $0.contentOffset.y + $0.contentInsets.top > 1
        } action: {
            isScrolled = $1
        }
        .onScrollGeometryChange(for: Bool.self) { [gap] in
            let down = $0.contentOffset.y + $0.contentInsets.top
            return down > 1 && !gap.contains(down)
        } action: {
            cutsTop = $1
        }
        .mask { softEdges }
        // To the screen's bottom edge, under the home indicator.
        .ignoresSafeArea(.container, edges: .bottom)
        .onChange(of: isOpen, initial: true) { follow(was: $0, opens: $1) }
    }

    /// The cards' dues while the wallet is open, and the spends under them.
    private var lists: some View {
        VStack(spacing: Self.between) {
            if showsDues {
                part("Card dues") {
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
                .onGeometryChange(for: CGFloat.self) {
                    $0.size.height
                } action: {
                    duesHeight = $0
                }
                .transition(Self.dues)
            }
            part("Recent activity") {
                ForEach(spends) { SpendRow(expense: $0, today: today) }
            }
        }
        .lineLimit(1)
    }

    private func part<Rows: View>(_ title: String, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(spacing: HomeList.underTitle) {
            Text(title)
                .font(Typeface.medium.font(15))
                .foregroundStyle(Color(.inkSoft))
                .frame(maxWidth: .infinity, minHeight: HomeList.title, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) { rows() }
        }
    }

    /// All of the list but its edges. The bottom fades over what is under the last row that fits, where only the open
    /// wallet's list has rows. The top fades while a row is under it.
    private var softEdges: some View {
        VStack(spacing: 0) {
            ZStack {
                LinearGradient(colors: [.clear, .black], startPoint: .top, endPoint: .bottom)
                Color.black.opacity(cutsTop ? 0 : 1)
            }
            .frame(height: Self.softTop)
            Color.black
            LinearGradient(colors: [.black, .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: indicator + air)
        }
        .animation(.easeOut(duration: 0.15), value: cutsTop)
    }

    /// The wallet has opened or closed. The spends move down as the dues come, and back up as they go.
    private func follow(was: Bool, opens: Bool) {
        wantsDues = opens
        // The first time: as the wallet is.
        guard was != opens else { return showsDues = opens }
        guard !reduceMotion else {
            // Nothing moves: the list goes, changes and comes back.
            withAnimation(.easeOut(duration: 0.15)) {
                isBetween = true
            } completion: {
                place.scrollTo(edge: .top)
                showsDues = wantsDues
                withAnimation(.easeOut(duration: 0.15)) { isBetween = false }
            }
            return
        }
        // A list that was scrolled goes back to its top first, so the spends don't jump as the dues go.
        guard !opens, isScrolled else { return withAnimation(move(opens: opens)) { showsDues = opens } }
        withAnimation(.smooth(duration: 0.25)) {
            place.scrollTo(edge: .top)
        } completion: {
            withAnimation(move(opens: wantsDues)) { showsDues = wantsDues }
        }
    }

    /// Closing, the spends wait until the dues have faded.
    private func move(opens: Bool) -> Animation { opens ? Self.move : Self.move.delay(Self.duesGo) }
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
