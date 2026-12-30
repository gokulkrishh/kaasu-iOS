import SwiftUI

/// The leather wallet and the cards in it, for the main screen and the splash alike. The leather is tan saddle calf
/// (owner, 29 Dec 2026), drawn by `scripts/art/leather.py`: the front (`WalletPocket`), the lining behind the cards
/// (`WalletBack`) and the front's surface for the light (`WalletBumps`).
struct WalletArt<Face: View>: View {
    let cards: [CreditCard.Art]
    let pose: WalletPose
    /// Before sign-in the cards carry no bank's or card network's mark (owner, 29 Dec 2026).
    var plain = false
    /// Points on screen for one design point.
    let scale: CGFloat
    /// How far each card leans, in degrees. Empty for none.
    var tilt: [Double] = []
    /// How deep the leather is pressed in, in design points.
    var press = 0.0
    var shadow = 1.0
    /// Moves the cards one after another when it changes.
    var isOpen = false
    /// How far the wallet is turned by hand, in degrees: `width` sideways, `height` up and down. The light on the
    /// leather and the cards moves with it, and with how the phone is held (`Tilt`).
    var turn = CGSize.zero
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
                    // A card just added falls in from above, as in the splash.
                    .transition(
                        reduceMotion
                            ? .opacity
                            : .offset(y: -620 * scale).combined(with: .opacity.animation(.easeOut(duration: 0.12))))
            }
            pocket
                .offset(y: pose.pocket * scale)
                .animation(spring(delay: 0), value: isOpen)
        }
        .frame(width: WalletPose.width * scale, height: pose.height * scale, alignment: .top)
    }

    private func card(_ index: Int) -> some View {
        let size = CGSize(width: WalletPose.card.width * scale, height: WalletPose.card.height * scale)
        let lean = tilt.indices.contains(index) ? tilt[index] : 0
        return CardFace(
            picture: plain ? Image(cards[index].plainImage) : cards[index].picture, size: size, radius: 13 * scale,
            turn: turn
        )
        .rotationEffect(.degrees(lean))
        .shadow(color: .black.opacity(0.3 * shadow), radius: 4.5 * scale, y: -2 * scale)
    }

    private var pocket: some View {
        let size = CGSize(width: WalletPose.pocket.width * scale, height: WalletPose.pocket.height * scale)
        return Leather(size: size, turn: turn)
            .layerEffect(
                ShaderLibrary.leatherPress(.float2(size), .float(press * scale)),
                maxSampleOffset: CGSize(width: 14, height: 14), isEnabled: press != 0
            )
            .shadow(color: .black.opacity(0.3 * shadow), radius: 3 * scale, y: -3 * scale)
            .shadow(color: .black.opacity(0.2 * shadow), radius: 6 * scale, y: 8 * scale)
            .background(alignment: .bottom) { lip }
            .overlay { face }
    }

    /// The back layer, showing a hair below the front one. Only under the lower part, so none of it shows in the
    /// pocket's mouth.
    private var lip: some View {
        UnevenRoundedRectangle(bottomLeadingRadius: 14 * scale, bottomTrailingRadius: 14 * scale)
            .fill(Color(.walletEdge))
            .frame(height: (WalletPose.pocket.height - 60) * scale)
            .offset(y: WalletPose.lip * scale)
    }

    /// Opening, the back card leads; closing, the front one does.
    private func delay(_ index: Int) -> Double {
        isOpen ? Double(index) * 0.045 : Double(cards.count - 1 - index) * 0.03
    }

    private func spring(delay: Double) -> Animation? {
        reduceMotion ? nil : .spring(duration: 0.5, bounce: 0.22).delay(delay)
    }
}

/// Where the light sits: the turn by hand, in degrees, and how the phone is held, as the shaders take it, 1 for 40
/// degrees.
private func lightTurn(_ turn: CGSize) -> CGSize {
    let tilt = Tilt.shared.turn
    return CGSize(width: turn.width / 40 + tilt.width, height: turn.height / 40 + tilt.height)
}

/// The front of the wallet, with the light where the turn puts it (`leatherLight`). It is `Animatable`, so the light
/// springs back with the wallet when the finger lets go. Facing you with the phone at rest, the picture is drawn as it
/// is and no shader runs.
private struct Leather: View, Animatable {
    let size: CGSize
    var turn: CGSize

    nonisolated var animatableData: CGSize.AnimatableData {
        get { turn.animatableData }
        set { turn.animatableData = newValue }
    }

    var body: some View {
        let light = lightTurn(turn)
        Image(.walletPocket)
            .resizable()
            .frame(width: size.width, height: size.height)
            .colorEffect(
                ShaderLibrary.leatherLight(.float2(size), .float2(light), .image(Image(.walletBumps))),
                isEnabled: light != .zero
            )
    }
}

/// One card, with a soft sheen on it where the turn puts it (`cardLight`). No band of light crosses it (owner, 29 Dec
/// 2026).
struct CardFace: View, Animatable {
    let picture: Image
    let size: CGSize
    let radius: CGFloat
    var turn: CGSize

    nonisolated var animatableData: CGSize.AnimatableData {
        get { turn.animatableData }
        set { turn.animatableData = newValue }
    }

    var body: some View {
        let light = lightTurn(turn)
        picture
            .resizable()
            .frame(width: size.width, height: size.height)
            .clipShape(.rect(cornerRadius: radius))
            .colorEffect(
                ShaderLibrary.cardLight(.float2(size), .float2(light)), isEnabled: light != .zero)
    }
}

extension CreditCard.Art {
    var picture: Image {
        switch self {
        case .regaliaGold: Image(.cardRegaliaGold)
        case .millennia: Image(.cardMillennia)
        case .swiggy: Image(.cardSwiggy)
        case .scanned(let scan): Image(uiImage: CardPictures.picture(scan.id))
        }
    }

    /// A dark tone from the card's picture, for its back.
    var backColor: Color {
        switch self {
        case .regaliaGold: Color(.cardBackGold)
        case .millennia: Color(.cardBackBlue)
        case .swiggy: Color(.cardBackDusk)
        case .scanned(let scan): Color(red: scan.back.x, green: scan.back.y, blue: scan.back.z)
        }
    }

    /// The words on its back, in the ink of its front.
    var backInk: Color {
        switch self {
        case .regaliaGold: Color(.cardInkGold)
        case .millennia, .swiggy, .scanned: .white
        }
    }

    /// The same card with no bank's or card network's mark, for before sign-in.
    var plainImage: ImageResource {
        switch self {
        case .regaliaGold: .cardPlainGold
        // An added card is the owner's, so it is never shown before sign-in.
        case .millennia, .scanned: .cardPlainBlue
        case .swiggy: .cardPlainDusk
        }
    }
}
