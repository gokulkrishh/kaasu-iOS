import Foundation

/// Where each part of the wallet is, in design points: the wallet is 358 wide, a card 330 by 208.
nonisolated struct WalletPose: Equatable {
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

    /// Open in no more than this height. Where the cards need more they stand closer together, every step shortened by
    /// the same amount, so the top card stops there and the pocket stays.
    static func open(_ count: Int, tallest: CGFloat) -> WalletPose {
        guard count > 1, open(count).height > tallest else { return open(count) }
        let step = (tallest - openRise - Self.pocket.height) / CGFloat(count - 1)
        return stacked(count, step: max(0, step), pocketGap: openRise)
    }

    /// The cards all the way in: only the mouth's dip shows the front one. Not used for now: the logo in Settings rests
    /// closed, with its cards a little out (owner, 30 Dec 2026).
    /// A card is as tall as the pocket, so any lower and it would show under the leather.
    static func shut(_ count: Int) -> WalletPose {
        let pocket: CGFloat = 9
        return WalletPose(cards: Array(repeating: pocket + 1, count: count), pocket: pocket)
    }

    /// With these cards down in the pocket, each as far as when the wallet is closed. The others and the pocket stay.
    func tucking(_ tucked: Set<Int>) -> WalletPose {
        let closed = Self.closed(cards.count)
        var pose = self
        for index in tucked where cards.indices.contains(index) {
            pose.cards[index] = pocket - closed.pocket + closed.cards[index]
        }
        return pose
    }

    /// The same wallet with its pocket at this height. The cards keep their places over it, also above the wallet's top.
    func moved(toPocket pocket: CGFloat) -> WalletPose {
        WalletPose(cards: cards.map { $0 + pocket - self.pocket }, pocket: pocket)
    }

    /// The part of a card in sight above the pocket: from its top to the first card in front of it, or to the leather.
    /// Nil where a card in front hides it.
    func strip(of card: Int) -> Range<CGFloat>? {
        let top = cards[card]
        let bottom = min(pocket, cards[(card + 1)...].min() ?? pocket)
        return top < bottom ? top..<bottom : nil
    }

    private static func stacked(_ count: Int, step: CGFloat, pocketGap: CGFloat = 16) -> WalletPose {
        let cards = (0..<count).map { CGFloat($0) * step }
        return WalletPose(cards: cards, pocket: (cards.last ?? 0) + pocketGap)
    }
}
