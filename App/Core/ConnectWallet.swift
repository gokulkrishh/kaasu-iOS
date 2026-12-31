import Foundation

/// Where the cards are in the wallet on the page that connects Gmail (owner, 30 Dec 2026: "this is fine", on the drawing
/// "The wallet stays"). It is the first screen's wallet, closed as that screen leaves it and as the main page has it,
/// and its cards stay tucked in with their tops showing (owner, the same day, on a picture of the page with its cards
/// standing: "keep the cards tucked in here"). The slider pushes them the rest of the way in, and once Gmail is
/// connected the owner's own cards come back up to where they were, one by one. So at rest and at the end it is the
/// main page's closed wallet, and nothing has to move before that page takes its place.
nonisolated enum ConnectWallet {
    enum Step: Equatable, Sendable {
        /// Tucked in, and pushed further in by the slider: 0 with its knob at rest, 1 at the end, where the knob stays
        /// while Gmail connects.
        case pushed(slid: Double)
        /// Connected: this many cards have come up again to where they are tucked, the one at the back first.
        case risen(Int)
    }

    /// Seconds from "Connected" until the first of the owner's cards comes up: after the haptic that says so.
    static let risesAfter = 0.35
    /// Seconds from each card coming up to the next.
    static let riseEvery = 0.22
    /// Seconds from the last card coming up until the words and the slider start to fade.
    static let rests = 0.5
    /// Seconds that fade is given. Then the main page takes over. Its wallet has its cards at rest and takes this one's
    /// place in a single frame, so the last card has to be at rest here by then, or it would be seen to jump. It comes
    /// up on a spring of half a second with a little bounce: 0.8 seconds into it a card is within a quarter of a point
    /// of its place.
    static let fades = 0.35

    /// The closed wallet, with its cards as far in as the step has them. The leather is where the closed wallet has it
    /// at every step, and with the knob at rest or every card up again it is that very wallet.
    static func pose(_ step: Step, cards count: Int) -> WalletPose {
        let closed = WalletPose.closed(count)
        // As deep as the shut wallet has them: any lower and a card would show under the leather.
        let shut = WalletPose.shut(count)
        let inside = closed.pocket + (shut.cards.first ?? shut.pocket) - shut.pocket
        var pose = closed
        switch step {
        case .pushed(let slid):
            // They go down together, as one stack under a thumb, and each stops once it is in.
            let down = sunk(at: slid) * (inside - (closed.cards.first ?? inside))
            pose.cards = closed.cards.map { min($0 + down, inside) }
        case .risen(let risen):
            pose.cards = closed.cards.enumerated().map { $0.offset < risen ? $0.element : inside }
        }
        return pose
    }

    /// How far in the cards are for a slider this far along: 0 tucked, 1 all the way in. They are in by the point
    /// where letting go counts, so the wallet has taken them before Gmail is asked.
    static func sunk(at slid: Double) -> Double { min(max(slid / SlideProgress.enough, 0), 1) }
}
