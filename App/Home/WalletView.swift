import SwiftUI

/// The credit cards, as a wallet, on the main page and on sign-up. Closed, the cards are tucked in and the leather says
/// what is due. A tap brings the cards up in a stack and the wallet slides down, with each card's due on it, so nothing
/// is written over a card. A tap on a card opens its page; a tap on the leather closes the wallet. A sideways drag
/// turns it (`TurnsWithFinger`), and the light on it moves with the turn. On sign-up it has no dues and no card pages,
/// and any tap closes or opens it. It starts open there, and soon the cards slide in by themselves.
struct WalletView: View {
    let cards: [CreditCard]
    /// Nil before sign-in: nothing is written on the leather.
    let dues: Money?
    let width: CGFloat
    /// Its width while open, where there isn't room for all of it.
    let openWidth: CGFloat?
    /// Lets a card grow into its page. Nil before sign-in: a card opens nothing.
    let zoom: Namespace.ID?
    /// Before sign-in the cards are plain, with no bank's mark (owner, 29 Dec 2026).
    let isSignUp: Bool
    /// Off while the splash's own wallet stands in for this one.
    let isShown: Bool
    /// Seconds from when it is shown until the cards slide in.
    let rest: Double
    /// Before sign-in the cards stand out of the wallet as the splash leaves them, then slide in by themselves, once
    /// each launch. True once they have, or once the owner has touched the wallet, which is then theirs.
    @Binding var hasSettled: Bool
    /// Told when காசு on the leather is pressed and when it is let go. Nil where the word does nothing.
    let pressesWord: ((Bool) -> Void)?

    @State private var isOpen: Bool
    @State private var turn = DebugLaunch.turned ? CGSize(width: 20, height: 0) : .zero
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(
        cards: [CreditCard], dues: Money? = nil, width: CGFloat, openWidth: CGFloat? = nil, zoom: Namespace.ID? = nil,
        isSignUp: Bool = false, isShown: Bool = true, rest: Double = 0,
        hasSettled: Binding<Bool> = .constant(true), pressesWord: ((Bool) -> Void)? = nil
    ) {
        self.cards = cards
        self.dues = dues
        self.width = width
        self.openWidth = openWidth
        self.zoom = zoom
        self.isSignUp = isSignUp
        self.isShown = isShown
        self.rest = rest
        _hasSettled = hasSettled
        self.pressesWord = pressesWord
        _isOpen = State(initialValue: !hasSettled.wrappedValue || DebugLaunch.walletOpen)
    }

    private var scale: CGFloat { (isOpen ? openWidth ?? width : width) / WalletPose.width }
    private var pose: WalletPose { isOpen ? .open(cards.count) : .closed(cards.count) }

    var body: some View {
        WalletArt(
            cards: cards.map(\.art), pose: pose, plain: isSignUp, scale: scale, isOpen: isOpen, turn: turn,
            zoom: zoom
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

    /// Over the cards: each one's visible strip when open, their tops when closed.
    @ViewBuilder private var tapAreas: some View {
        if isOpen, zoom != nil {
            VStack(spacing: 0) {
                ForEach(cards) { card in
                    NavigationLink(value: HomeRoute.walletCard(card.id)) {
                        Color.clear.contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                    .frame(height: WalletPose.openStep * scale)
                    .accessibilityLabel("\(card.name), \(card.lastFour)")
                    .accessibilityHint("Opens the card")
                }
            }
        } else {
            Color.clear
                .frame(height: pose.pocket * scale)
                .contentShape(.rect)
                .onTapGesture(perform: toggle)
                .accessibilityHidden(true)
        }
    }

    private func toggle() {
        hasSettled = true
        withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22)) {
            isOpen.toggle()
        }
    }

    private var face: some View {
        ZStack {
            if let dues {
                closedFace(dues).opacity(isOpen ? 0 : 1).accessibilityHidden(isOpen)
                openFace(dues).opacity(isOpen ? 1 : 0).accessibilityHidden(!isOpen)
            }
            Button(action: toggle) {
                Color.clear.contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isOpen ? "Close wallet" : "Open wallet, \(cards.count) cards")
            if let pressesWord {
                WordPress(scale: scale) { isDown in
                    if isDown { hasSettled = true }
                    pressesWord(isDown)
                }
            }
        }
        // The words are part of the drawing, so they grow with the wallet and not with the text size. `CardDuesList`
        // under the wallet says the same at larger text sizes.
        .foregroundStyle(Color(.walletInk))
        .shadow(color: .black.opacity(0.75), radius: 1, y: 1)
    }

    private func closedFace(_ dues: Money) -> some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Card dues").font(font(15))
                PrivateText(dues.text).font(font(28, .bold))
            }
            Spacer(minLength: 12)
            if let next = cards.first {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Next, \(next.dueDate.short)")
                    PrivateText(next.due.text).fontWeight(.semibold)
                }
                .font(font(15))
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 30 * scale)
        // Above காசு, which is pressed into the leather near its bottom edge.
        .padding(.bottom, 46 * scale)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .accessibilityElement(children: .combine)
    }

    private func openFace(_ dues: Money) -> some View {
        VStack(spacing: 0) {
            ForEach(cards) { card in
                HStack(spacing: 8 * scale) {
                    Image(card.art.image)
                        .resizable()
                        .frame(width: 27 * scale, height: 17 * scale)
                        .clipShape(.rect(cornerRadius: 2 * scale))
                        .accessibilityHidden(true)
                    Text("\(Text(card.name).fontWeight(.semibold)) \(card.lastFour)")
                    Spacer(minLength: 4)
                    Text(card.dueDate.short).font(font(13))
                    PrivateText(card.due.text)
                        .fontWeight(.semibold)
                        .frame(minWidth: 62 * scale, alignment: .trailing)
                }
                .frame(height: 30 * scale)
                .accessibilityElement(children: .combine)
            }
            Color(.walletInk).opacity(0.35).frame(height: 1)
            HStack {
                Text("Card dues")
                Spacer()
                PrivateText(dues.text)
            }
            .font(font(15, .bold))
            .frame(height: 31 * scale)
            .accessibilityElement(children: .combine)
        }
        .font(font(15))
        .lineLimit(1)
        .padding(.horizontal, 27 * scale)
        // Below the pocket's mouth and above காசு.
        .padding(.top, 44 * scale)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size * scale, weight: weight)
    }
}

/// Where காசு is pressed into the leather, over the button that opens and closes the wallet, so a press here does neither.
private struct WordPress: View {
    let scale: CGFloat
    let changed: (Bool) -> Void

    /// It lets go by itself when the touch ends in any way, also when a turn of the wallet or a call takes it over.
    @GestureState private var isDown = false

    /// The word's middle above the wallet's bottom edge, in design points (`leather.py`).
    private static let middle: CGFloat = 28.4

    var body: some View {
        let height = max(44, 44 * scale)
        Color.clear
            .frame(width: max(44, 72 * scale), height: height)
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).updating($isDown) { _, isDown, _ in isDown = true })
            .onChange(of: isDown) { _, isDown in changed(isDown) }
            .padding(.bottom, max(0, Self.middle * scale - height / 2))
            .frame(maxHeight: .infinity, alignment: .bottom)
            .accessibilityHidden(true)
    }
}

/// What the wallet's leather says, as rows that grow with the text size.
struct CardDuesList: View {
    let cards: [CreditCard]
    let dues: Money

    var body: some View {
        PageSection(title: "Card dues", total: dues.text) {
            FoldingRows(items: cards, what: "cards") { card in
                NavigationLink(value: HomeRoute.card(card.id)) {
                    AmountRow(name: card.name, note: "Due \(card.dueDate.short)", value: card.due.text) { EmptyView() }
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
