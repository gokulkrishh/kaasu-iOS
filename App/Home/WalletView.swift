import SwiftUI

/// The credit cards, as a wallet, on the main page and on sign-up. Closed, the cards are tucked in and the leather says
/// what is due. A tap brings the cards up in a stack and the wallet slides down, with each card's due on it, so nothing
/// is written over a card. A tap on a card opens its page; a tap on the leather closes the wallet. A sideways drag turns
/// it (`TurnsWithFinger`). On sign-up it has no dues and no card pages, so any tap opens or closes it.
struct WalletView: View {
    let cards: [CreditCard]
    /// Nil before sign-in: nothing is written on the leather.
    var dues: Money?
    let width: CGFloat
    /// Its width while open, where there isn't room for all of it.
    var openWidth: CGFloat?
    /// Lets a card grow into its page. Nil before sign-in: a card opens nothing.
    var zoom: Namespace.ID?

    @State private var isOpen = DebugLaunch.walletOpen
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var scale: CGFloat { (isOpen ? openWidth ?? width : width) / WalletPose.width }
    private var pose: WalletPose { isOpen ? .open(cards.count) : .closed(cards.count) }

    var body: some View {
        WalletArt(
            cards: cards.map(\.art), pose: pose, scale: scale, isOpen: isOpen, zoom: zoom
        ) { face }
        .overlay(alignment: .top) { taps }
        .modifier(TurnsWithFinger())
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Wallet")
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
    }

    /// Over the cards: each one's visible strip when open, their tops when closed.
    @ViewBuilder private var taps: some View {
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
        withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22)) { isOpen.toggle() }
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
        .padding(.bottom, 28 * scale)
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
        .padding(.top, 66 * scale)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size * scale, weight: weight)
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
