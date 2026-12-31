import SwiftUI

/// The credit cards, as a wallet, on the main page and on sign-up. Closed, the cards are tucked in. A tap brings the cards
/// up in a stack and the wallet slides down. Nothing is written on the leather but காசு, and nothing over a card: what is
/// due on each card is in the list under the wallet (`HomeListView`; owner, 30 Dec 2026). A tap on a card opens its page;
/// a tap on the leather closes the wallet. A sideways drag turns it (`TurnsWithFinger`), and the light on it moves with
/// the turn. On sign-up it has no card pages, and any tap closes or opens it. It starts open there, and soon the cards
/// slide in by themselves.
struct WalletView: View {
    let cards: [CreditCard]
    let width: CGFloat
    /// Its width while open, where there isn't room for all of it.
    let openWidth: CGFloat?
    /// How tall the open wallet may stand, where something is above it.
    let tallest: CGFloat
    /// Whether a tap on a standing card opens its page. Off before sign-in.
    let opensCards: Bool
    /// Before sign-in the cards are plain, with no bank's mark (owner, 29 Dec 2026).
    let isSignUp: Bool
    /// Off while the splash's own wallet stands in for this one.
    let isShown: Bool
    /// Seconds from when it is shown until the cards slide in.
    let rest: Double
    /// Before sign-in the cards stand out of the wallet as the splash leaves them, then slide in by themselves, once
    /// each launch. True once they have, or once the owner has touched the wallet, which is then theirs.
    @Binding var hasSettled: Bool
    /// The cards put down in the open wallet, to see the ones behind them. The page keeps them, as its list puts them
    /// down. Closing the wallet forgets them.
    @Binding var tucked: Set<CreditCard.ID>
    /// What a tap on காசு on the leather does. Nil where the word is only leather.
    let tapsWord: (() -> Void)?
    /// Told each time the wallet opens or closes.
    let changed: (Bool) -> Void

    @State private var isOpen: Bool
    @State private var turn = DebugLaunch.turned ? CGSize(width: 20, height: 0) : .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        cards: [CreditCard], width: CGFloat, openWidth: CGFloat? = nil,
        tallest: CGFloat = .infinity, opensCards: Bool = false, isSignUp: Bool = false, isShown: Bool = true,
        rest: Double = 0,
        hasSettled: Binding<Bool> = .constant(true), tucked: Binding<Set<CreditCard.ID>> = .constant([]),
        tapsWord: (() -> Void)? = nil, changed: @escaping (Bool) -> Void = { _ in }
    ) {
        self.cards = cards
        self.width = width
        self.openWidth = openWidth
        self.tallest = tallest
        self.opensCards = opensCards
        self.isSignUp = isSignUp
        self.isShown = isShown
        self.rest = rest
        _hasSettled = hasSettled
        _tucked = tucked
        self.tapsWord = tapsWord
        self.changed = changed
        _isOpen = State(initialValue: !hasSettled.wrappedValue || DebugLaunch.walletOpen)
    }

    private var scale: CGFloat { (isOpen ? openWidth ?? width : width) / WalletPose.width }
    private var pose: WalletPose {
        guard isOpen else { return .closed(cards.count) }
        return .open(cards.count, tallest: tallest / scale).tucking(
            Set(cards.indices.filter { tucked.contains(cards[$0].id) }))
    }

    var body: some View {
        WalletArt(
            cards: cards.map(\.art), pose: pose, plain: isSignUp, scale: scale, isOpen: isOpen, turn: turn
        ) { face }
        .overlay(alignment: .top) { tapAreas }
        .modifier(TurnsWithFinger(turn: $turn) { hasSettled = true })
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Wallet")
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
        .task(id: isShown) { await settle() }
    }

    private func settle() async {
        guard isShown, !hasSettled, !DebugLaunch.walletOpen else { return }
        try? await Task.sleep(for: .seconds(rest))
        guard !Task.isCancelled, !hasSettled else { return }
        toggle()
    }

    /// Over the cards. Open, a standing card's part in sight opens its page. Anywhere else opens or closes the wallet.
    private var tapAreas: some View {
        ZStack(alignment: .top) {
            Color.clear
                .frame(height: pose.pocket * scale)
                .contentShape(.rect)
                .onTapGesture(perform: toggle)
                .accessibilityHidden(true)
            if isOpen, opensCards {
                ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                    if !tucked.contains(card.id), let strip = pose.strip(of: index) {
                        NavigationLink(value: HomeRoute.card(card.id)) {
                            Color.clear.contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .frame(height: (strip.upperBound - strip.lowerBound) * scale)
                        .accessibilityLabel("\(card.name), \(card.lastFour)")
                        .accessibilityHint("Opens the card")
                        .offset(y: strip.lowerBound * scale)
                    }
                }
            }
        }
    }

    private func toggle() {
        hasSettled = true
        let opens = !isOpen
        withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22)) {
            isOpen = opens
            tucked = []
        }
        changed(opens)
    }

    private var face: some View {
        ZStack {
            Button(action: toggle) {
                Color.clear.contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isOpen ? "Close wallet" : "Open wallet, \(cards.count) cards")
            if let tapsWord {
                WordTap(scale: scale) {
                    hasSettled = true
                    tapsWord()
                }
            }
        }
    }
}

/// Where காசு is pressed into the leather, over the button that opens and closes the wallet, so a tap here does neither.
/// A drag from here turns the wallet, as from anywhere on it.
private struct WordTap: View {
    let scale: CGFloat
    let action: () -> Void

    /// The word's middle above the wallet's bottom edge, in design points (`leather.py`).
    private static let middle: CGFloat = 28.4

    var body: some View {
        let height = max(44, 44 * scale)
        Color.clear
            .frame(width: max(44, 72 * scale), height: height)
            .contentShape(.rect)
            .onTapGesture(perform: action)
            .padding(.bottom, max(0, Self.middle * scale - height / 2))
            .frame(maxHeight: .infinity, alignment: .bottom)
            .accessibilityHidden(true)
    }
}

/// The cards' dues as rows that grow with the text size. Not shown for now: home's list has them (`HomeListView`).
struct CardDuesList: View {
    let cards: [CreditCard]
    let dues: Money

    var body: some View {
        PageSection(title: "Card dues", total: dues.text) {
            FoldingRows(items: cards, what: "cards") { card in
                NavigationLink(value: HomeRoute.card(card.id)) {
                    AmountRow(
                        name: card.name, note: card.dueDate.map { "Due \($0.short)" } ?? "Nothing due yet",
                        value: card.due?.text ?? "—"
                    ) { EmptyView() }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
