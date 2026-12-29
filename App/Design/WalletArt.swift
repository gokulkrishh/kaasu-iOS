import SwiftUI

/// Where each part of the wallet is, in design points: the wallet is 358 wide, a card 330 by 208.
struct WalletPose {
    static let width: CGFloat = 358
    static let card = CGSize(width: 330, height: 208)
    static let pocket = CGSize(width: 358, height: 208)
    static let back = CGSize(width: 358, height: 120)

    /// How much of each card shows when the wallet is open: the bank's name and little more, and still enough to tap.
    static let openStep: CGFloat = 48

    var cards: [CGFloat]
    var pocket: CGFloat

    var back: CGFloat { pocket - 8 }
    var height: CGFloat { pocket + Self.pocket.height }

    /// The cards tucked in, their tops showing.
    static func closed(_ count: Int) -> WalletPose { stacked(count, step: 14) }
    /// The cards up in a stack, the wallet below them. The last card stays in the pocket.
    static func open(_ count: Int) -> WalletPose { stacked(count, step: openStep, pocketGap: openStep + 16) }

    private static func stacked(_ count: Int, step: CGFloat, pocketGap: CGFloat = 16) -> WalletPose {
        let cards = (0..<count).map { CGFloat($0) * step }
        return WalletPose(cards: cards, pocket: (cards.last ?? 0) + pocketGap)
    }
}

/// The leather wallet and the cards in it, for the main screen and the splash alike.
struct WalletArt<Face: View>: View {
    let cards: [CreditCard.Art]
    let pose: WalletPose
    /// Points on screen for one design point.
    let scale: CGFloat
    /// How far light has crossed each card, 0 to 1. Empty for none.
    var light: [Double] = []
    /// How far each card leans, in degrees. Empty for none.
    var tilt: [Double] = []
    /// How deep the leather is pressed in, in design points.
    var press = 0.0
    var shadow = 1.0
    /// Moves the cards one after another when it changes.
    var isOpen = false
    /// Lets a card grow into its page. Nil where the wallet is only a picture.
    var zoom: Namespace.ID?
    @ViewBuilder let face: Face

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .top) {
            Image(.walletBack)
                .resizable()
                .frame(width: WalletPose.back.width * scale, height: WalletPose.back.height * scale)
                .offset(y: pose.back * scale)
                .animation(spring(delay: 0), value: isOpen)
            ForEach(cards.indices, id: \.self) { index in
                card(index)
                    .offset(y: pose.cards[index] * scale)
                    .animation(spring(delay: delay(index)), value: isOpen)
            }
            pocket
                .offset(y: pose.pocket * scale)
                .animation(spring(delay: 0), value: isOpen)
        }
        .frame(width: WalletPose.width * scale, height: pose.height * scale, alignment: .top)
    }

    private func card(_ index: Int) -> some View {
        let size = CGSize(width: WalletPose.card.width * scale, height: WalletPose.card.height * scale)
        let progress = light.indices.contains(index) ? light[index] : 0
        let lean = tilt.indices.contains(index) ? tilt[index] : 0
        return Image(cards[index].image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .clipShape(.rect(cornerRadius: 13 * scale))
            .colorEffect(
                ShaderLibrary.cardLight(.float2(size), .float(progress)), isEnabled: progress > 0 && progress < 1
            )
            .modifier(ZoomSource(id: cards[index], namespace: zoom))
            .rotationEffect(.degrees(lean))
            .shadow(color: .black.opacity(0.3 * shadow), radius: 4.5 * scale, y: -2 * scale)
    }

    private var pocket: some View {
        let size = CGSize(width: WalletPose.pocket.width * scale, height: WalletPose.pocket.height * scale)
        return Image(.walletPocket)
            .resizable()
            .frame(width: size.width, height: size.height)
            .layerEffect(
                ShaderLibrary.leatherPress(.float2(size), .float(press * scale)),
                maxSampleOffset: CGSize(width: 14, height: 14), isEnabled: press != 0
            )
            .shadow(color: .black.opacity(0.3 * shadow), radius: 3 * scale, y: -3 * scale)
            .shadow(color: .black.opacity(0.2 * shadow), radius: 6 * scale, y: 8 * scale)
            .overlay { face }
    }

    /// Opening, the back card leads; closing, the front one does.
    private func delay(_ index: Int) -> Double {
        isOpen ? Double(index) * 0.045 : Double(cards.count - 1 - index) * 0.03
    }

    private func spring(delay: Double) -> Animation? {
        reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22).delay(delay)
    }
}

private struct ZoomSource: ViewModifier {
    let id: CreditCard.Art
    let namespace: Namespace.ID?

    func body(content: Content) -> some View {
        if let namespace {
            content.matchedTransitionSource(id: id, in: namespace)
        } else {
            content
        }
    }
}

extension CreditCard.Art {
    var image: ImageResource {
        switch self {
        case .regaliaGold: .cardRegaliaGold
        case .millennia: .cardMillennia
        case .swiggy: .cardSwiggy
        }
    }
}
