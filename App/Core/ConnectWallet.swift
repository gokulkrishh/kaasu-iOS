import Foundation

/// Where the cards are in the wallet on the page that connects Gmail (owner, 30 Dec 2026: "this is fine", on the drawing
/// "The wallet stays"). It is the first screen's wallet and it stays where it is: only its cards move. Blank cards stand
/// in it, the slider pushes them in, and once Gmail is connected the owner's own cards come up one by one, then tuck in
/// as the main page has them.
nonisolated enum ConnectWallet {
    enum Step: Equatable, Sendable {
        /// The cards tucked in, their tops showing: as the first screen leaves the wallet and as the main page has it.
        case tucked
        /// The cards standing in the wallet, pushed down by the slider: 0 with its knob at rest, 1 at the end.
        case standing(slid: Double)
        /// All the way in, while Gmail connects.
        case inside
        /// Connected: this many cards have come up again, the one at the back first.
        case risen(Int)

        /// Whether cards stand out of the wallet. As that changes they go one after another, as in the wallet
        /// everywhere else: coming out the back card leads, going in the front one does (`WalletArt`).
        var isOut: Bool {
            switch self {
            case .tucked, .inside: false
            case .standing: true
            case .risen(let risen): risen > 0
            }
        }
    }

    /// Seconds from the page arriving until the blank cards come up, so they are seen to.
    static let opensAfter = 0.35
    /// Seconds from "Connected" until the first of the owner's cards comes up: after the haptic that says so.
    static let risesAfter = 0.35
    /// Seconds from each card coming up to the next.
    static let riseEvery = 0.22
    /// Seconds the owner's cards stand once the last has come up, before they tuck in.
    static let stands = 1.0
    /// Seconds from when the cards start to tuck in until the main page takes over. That page's wallet has its cards at
    /// rest and takes this one's place in a single frame, so the cards have to be at rest here first, or they would be
    /// seen to jump. The wallet moves them on a spring of half a second with a little bounce, each card 0.03 seconds
    /// after the one in front of it (`WalletArt`): 0.8 seconds into it a card is within a quarter of a point of its
    /// place, and the card at the back sets off last.
    static func tuck(cards count: Int) -> Double { 0.8 + 0.03 * Double(max(count - 1, 0)) }

    /// The pocket is where the open wallet has it at every step, so the leather never moves. `tallest` is how tall the
    /// wallet may stand, in design points, where something is above it: with many cards they then stand closer
    /// together, as on the main page (`WalletPose.open(_:tallest:)`). The page draws it counted from the closed
    /// wallet's pocket (`WalletPose.moved(toPocket:)`), which changes no distance in it.
    static func pose(_ step: Step, cards count: Int, tallest: CGFloat = .infinity) -> WalletPose {
        let open = WalletPose.open(count, tallest: tallest)
        // As deep as the shut wallet has them: any lower and a card would show under the leather.
        let shut = WalletPose.shut(count)
        let inside = open.pocket + (shut.cards.first ?? shut.pocket) - shut.pocket
        var pose = open
        switch step {
        case .tucked:
            return open.tucking(Set(open.cards.indices))
        case .standing(let slid):
            // They go down together, as one stack under a thumb, and each stops once it is in.
            let down = sunk(at: slid) * (inside - (open.cards.first ?? inside))
            pose.cards = open.cards.map { min($0 + down, inside) }
        case .inside:
            pose.cards = open.cards.map { _ in inside }
        case .risen(let risen):
            pose.cards = open.cards.enumerated().map { $0.offset < risen ? $0.element : inside }
        }
        return pose
    }

    /// How far in the cards are for a slider this far along: 0 standing, 1 all the way in. They are in by the point
    /// where letting go counts, so the wallet has taken them before Gmail is asked.
    static func sunk(at slid: Double) -> Double { min(max(slid / SlideProgress.enough, 0), 1) }
}
