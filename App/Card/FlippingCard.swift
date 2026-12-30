import SwiftUI

/// A card that a tap turns over (owner, 30 Dec 2026). The back says what the card is, and nothing about money.
struct FlippingCard: View {
    let card: CreditCard
    let size: CGSize
    let isFlipped: Bool
    let flip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var radius: CGFloat { size.width * 13 / WalletPose.card.width }

    var body: some View {
        Button(action: flip) {
            TwoSides(turn: isFlipped ? 1 : 0, fades: reduceMotion) {
                CardFace(picture: card.art.picture, size: size, radius: radius, turn: .zero)
            } back: {
                CardBack(
                    draft: CardDraft(
                        // With no name of its own, a card is kept under its bank's.
                        bank: card.bank, name: card.name == card.bank ? nil : card.name, kind: card.kind,
                        network: card.network,
                        lastFour: card.lastFour),
                    tone: card.art.backColor, ink: card.art.backInk, size: size, radius: radius)
            }
            .contentShape(.rect(cornerRadius: radius))
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.5), value: isFlipped)
        .accessibilityLabel("\(card.bank) \(card.name)")
    }
}

/// Two pictures back to back. It is `Animatable`, so the side in sight changes as the card stands on its edge.
struct TwoSides<Front: View, Back: View>: View, Animatable {
    /// 0 is the front, 1 the back.
    var turn: Double
    /// With Reduce Motion one side fades into the other.
    let fades: Bool
    @ViewBuilder let front: Front
    @ViewBuilder let back: Back

    nonisolated var animatableData: Double {
        get { turn }
        set { turn = newValue }
    }

    var body: some View {
        let showsBack = fades ? turn : (turn > 0.5 ? 1 : 0)
        ZStack {
            front.opacity(1 - showsBack)
            back
                // Turned already, so its words read the right way round once the card is over.
                .rotation3DEffect(.degrees(fades ? 0 : 180), axis: (x: 0, y: 1, z: 0))
                .opacity(showsBack)
        }
        .rotation3DEffect(.degrees(fades ? 0 : turn * 180), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
    }
}

/// The card's own details, under a stripe like a real card's. The app keeps only the last four digits, so the others
/// are dots, and there is no expiry, name or CVV.
struct CardBack: View {
    /// What it says. While a card is being added, a part of it may not be known yet.
    let draft: CardDraft
    let tone: Color
    let ink: Color
    let size: CGSize
    let radius: CGFloat

    private var scale: CGFloat { size.width / WalletPose.card.width }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Color.black.opacity(0.75)
                .frame(height: 36 * scale)
                .padding(.top, 18 * scale)
            VStack(alignment: .leading, spacing: 0) {
                number
                Spacer(minLength: 0)
                Grid(alignment: .leading, horizontalSpacing: 12 * scale, verticalSpacing: 10 * scale) {
                    GridRow {
                        detail("Bank", draft.bank)
                        detail("Card", draft.name)
                    }
                    GridRow {
                        detail("Kind", draft.kind?.rawValue)
                        detail("Network", draft.network?.rawValue)
                    }
                }
            }
            .padding(.horizontal, 20 * scale)
            .padding(.vertical, 16 * scale)
        }
        .frame(width: size.width, height: size.height)
        .background(tone)
        .clipShape(.rect(cornerRadius: radius))
        .overlay { RoundedRectangle(cornerRadius: radius).strokeBorder(.white.opacity(0.14), lineWidth: 1) }
    }

    private var number: some View {
        HStack(spacing: 10 * scale) {
            ForEach(0..<3, id: \.self) { _ in Text(verbatim: "••••").opacity(0.55) }
            Text(verbatim: draft.lastFour ?? "••••").monospacedDigit().opacity(draft.lastFour == nil ? 0.55 : 1)
        }
        .font(Typeface.medium.font(fixed: 19 * scale))
        .foregroundStyle(ink)
        .lineLimit(1)
    }

    /// Part of the card's drawing, so the words grow with the card and not with the text size.
    private func detail(_ name: String, _ value: String?) -> some View {
        VStack(alignment: .leading, spacing: 2 * scale) {
            Text(verbatim: name.uppercased())
                .font(Typeface.semibold.font(fixed: 10.5 * scale))
                .tracking(0.8 * scale)
                .opacity(0.6)
            Text(verbatim: value ?? "—").font(Typeface.semibold.font(fixed: 16 * scale))
        }
        .foregroundStyle(ink)
        .lineLimit(1)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
