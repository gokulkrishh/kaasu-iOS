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
                CardFace(image: card.art.image, size: size, radius: radius, turn: .zero)
            } back: {
                CardBack(card: card, size: size, radius: radius)
            }
            .contentShape(.rect(cornerRadius: radius))
        }
        .buttonStyle(.plain)
        .animation(reduceMotion ? .easeOut(duration: 0.3) : .smooth(duration: 0.5), value: isFlipped)
        .accessibilityLabel("\(card.bank) \(card.name)")
    }
}

/// Two pictures back to back. It is `Animatable`, so the side in sight changes as the card stands on its edge.
private struct TwoSides<Front: View, Back: View>: View, Animatable {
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

/// The card's own details, under a stripe like a real card's. The app keeps only the last four digits, so there is no
/// full number, expiry, name or CVV.
private struct CardBack: View {
    let card: CreditCard
    let size: CGSize
    let radius: CGFloat

    private var scale: CGFloat { size.width / WalletPose.card.width }

    var body: some View {
        VStack(spacing: 0) {
            Color.black.opacity(0.75)
                .frame(height: 36 * scale)
                .padding(.top, 18 * scale)
            VStack(spacing: 0) {
                line("Bank", card.bank)
                line("Card", card.name)
                line("Kind", card.kind.rawValue)
                line("Network", card.network.rawValue)
                line("Ends in", card.lastFour)
            }
            .padding(.horizontal, 20 * scale)
            .padding(.vertical, 12 * scale)
        }
        .frame(width: size.width, height: size.height)
        .background(Color(card.art.backColor))
        .clipShape(.rect(cornerRadius: radius))
        .overlay { RoundedRectangle(cornerRadius: radius).strokeBorder(.white.opacity(0.14), lineWidth: 1) }
    }

    /// Part of the card's drawing, so the words grow with the card and not with the text size.
    private func line(_ name: String, _ value: String) -> some View {
        HStack {
            Text(verbatim: name).font(Typeface.regular.font(fixed: 14 * scale)).foregroundStyle(Color(.inkSoft))
            Spacer()
            Text(verbatim: value).font(Typeface.medium.font(fixed: 14 * scale)).foregroundStyle(Color(.ink))
        }
        .lineLimit(1)
        .frame(maxHeight: .infinity)
    }
}
