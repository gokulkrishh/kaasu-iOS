import SwiftUI

/// Where each part of the wallet is, in design points: the wallet is 358 wide, a card 330 by 208.
struct WalletPose {
    static let width: CGFloat = 358
    static let card = CGSize(width: 330, height: 208)
    static let pocket = CGSize(width: 358, height: 208)
    static let back = CGSize(width: 358, height: 120)

    /// How much of each card shows when the wallet is open: the bank's name and little more, and still enough to tap.
    static let openStep: CGFloat = 48
    /// How much of the front card shows above the pocket then. Less than the others, so the stack sits down in the wallet
    /// (owner, 29 Dec 2026).
    static let openRise: CGFloat = 44
    /// The leather's thickness: how much of the back layer shows under the front one.
    static let lip: CGFloat = 2.6

    var cards: [CGFloat]
    var pocket: CGFloat

    var back: CGFloat { pocket - 9 }
    var height: CGFloat { pocket + Self.pocket.height }

    /// The cards tucked in, their tops showing.
    static func closed(_ count: Int) -> WalletPose { stacked(count, step: 14) }
    /// The cards up in a stack, the wallet below them. The last card stays in the pocket.
    static func open(_ count: Int) -> WalletPose { stacked(count, step: openStep, pocketGap: openRise) }

    private static func stacked(_ count: Int, step: CGFloat, pocketGap: CGFloat = 16) -> WalletPose {
        let cards = (0..<count).map { CGFloat($0) * step }
        return WalletPose(cards: cards, pocket: (cards.last ?? 0) + pocketGap)
    }
}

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
    /// How far light has crossed each card, 0 to 1. Empty where the wallet moves it itself, on a turn to the left.
    var light: [Double] = []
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
    /// Lets a card grow into its page. Nil where the wallet is only a picture.
    var zoom: Namespace.ID?
    @ViewBuilder let face: Face

    /// How many times light has crossed each card, and how far it is across now. It crosses when the wallet is turned
    /// to the left, not when it opens or closes (`LeftGlint`; owner, 29 Dec 2026).
    @State private var crossings: [Int: Double] = [:]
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
        .modifier(
            WatchesLeftTurn(turn: turn, cards: cards.count, isOn: light.isEmpty && !reduceMotion, play: glint))
    }

    private func glint() {
        for index in cards.indices {
            let slow = Animation.easeInOut(duration: LeftGlint.crossing).delay(Double(index) * LeftGlint.apart)
            withAnimation(slow) { crossings[index, default: 0] += 1 }
        }
    }

    private func card(_ index: Int) -> some View {
        let size = CGSize(width: WalletPose.card.width * scale, height: WalletPose.card.height * scale)
        let progress = light.indices.contains(index) ? light[index] : crossings[index, default: 0]
        let lean = tilt.indices.contains(index) ? tilt[index] : 0
        return CardFace(
            image: plain ? cards[index].plainImage : cards[index].image, size: size, radius: 13 * scale,
            turn: turn
        )
        .modifier(Glint(size: size, progress: progress))
        .modifier(ZoomSource(id: cards[index], namespace: zoom))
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

/// One card, with a soft sheen on it where the turn puts it (`cardLight`).
private struct CardFace: View, Animatable {
    let image: ImageResource
    let size: CGSize
    let radius: CGFloat
    var turn: CGSize

    nonisolated var animatableData: CGSize.AnimatableData {
        get { turn.animatableData }
        set { turn.animatableData = newValue }
    }

    var body: some View {
        let light = lightTurn(turn)
        Image(image)
            .resizable()
            .frame(width: size.width, height: size.height)
            .clipShape(.rect(cornerRadius: radius))
            .colorEffect(
                ShaderLibrary.cardLight(.float2(size), .float(0), .float2(light)), isEnabled: light != .zero)
    }
}

/// The band of light that crosses a card (`cardLight`), once for each whole number `progress` goes up by. It is apart
/// from the sheen because a finger moves that without animation, which would end this one half way.
private struct Glint: ViewModifier, Animatable {
    let size: CGSize
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        let part = progress - progress.rounded(.down)
        content.colorEffect(
            ShaderLibrary.cardLight(.float2(size), .float(part), .float2(CGSize.zero)), isEnabled: part > 0)
    }
}

/// Calls `play` when the wallet is turned, or the phone tipped, to the left (`LeftGlint`). It reads the tilt here, so
/// the whole wallet isn't worked out again each time the phone moves.
private struct WatchesLeftTurn: ViewModifier {
    let turn: CGSize
    let cards: Int
    let isOn: Bool
    let play: () -> Void

    @State private var glint = LeftGlint()

    func body(content: Content) -> some View {
        content.onChange(of: isOn ? lightTurn(turn).width : 0) { _, sideways in
            var next = glint
            let plays = next.plays(at: sideways, time: Date.now.timeIntervalSinceReferenceDate, cards: cards)
            if next != glint { glint = next }
            if plays { play() }
        }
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

    /// The same card with no bank's or card network's mark, for before sign-in.
    var plainImage: ImageResource {
        switch self {
        case .regaliaGold: .cardPlainGold
        case .millennia: .cardPlainBlue
        case .swiggy: .cardPlainDusk
        }
    }
}
