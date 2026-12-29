import SwiftUI

/// The credit cards, as a wallet. Closed, the cards are tucked in and the leather says what is due. A tap brings the
/// cards up in a stack and the wallet slides down, with each card's due on it, so nothing is written over a card.
struct WalletView: View {
    let cards: [CreditCard]
    let dues: Money
    let width: CGFloat

    @State private var isOpen = DebugLaunch.walletOpen
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var scale: CGFloat { width / WalletPose.width }

    var body: some View {
        WalletArt(
            cards: cards.map(\.art), pose: isOpen ? .open(cards.count) : .closed(cards.count), scale: scale,
            isOpen: isOpen
        ) { face }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Wallet")
        .sensoryFeedback(.impact(weight: .light), trigger: isOpen)
    }

    private var face: some View {
        ZStack {
            closedFace.opacity(isOpen ? 0 : 1).accessibilityHidden(isOpen)
            openFace.opacity(isOpen ? 1 : 0).accessibilityHidden(!isOpen)
            Button {
                withAnimation(reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22)) { isOpen.toggle() }
            } label: {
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

    private var closedFace: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Card dues").font(font(15))
                PrivateText(dues.text).font(font(28, .bold))
            }
            Spacer(minLength: 12)
            if let next = cards.first {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Next, \(next.dueDate)")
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

    private var openFace: some View {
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
                    Text(card.dueDate).font(font(13))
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
                AmountRow(name: card.name, note: "Due \(card.dueDate)", value: card.due.text) { EmptyView() }
            }
        }
    }
}
