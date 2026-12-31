import Foundation

/// The splash as a function of time, with no drawing in it: three cards fall into the wallet one after another, the
/// leather gives a little as each lands, then the wallet moves to its place on the first screen. On the way to home there is
/// only the move (`Motion`).
/// Each card is on its way down only as the one before it lands, so each landing is seen. Seconds and design points
/// (the wallet is 358 points wide).
nonisolated enum SplashTimeline {
    static let cards = 3
    static let settleStart = 1.08
    static let length = 1.5
    /// How long the cards stand in sight, from the last landing, before they slide down into the wallet.
    static let rest = 1.0
    /// What is left of that once the splash is over.
    static var restAfterSplash: Double { landing(cards - 1) + rest - length }
    /// From a tap that skips the splash, while the first screen fades in.
    static let restAfterSkip = 0.65

    private static let fall = 0.34
    private static let dent = 7.0
    private static let springBack = 0.35

    static func fallStart(_ card: Int) -> Double { 0.08 + 0.27 * Double(card) }
    static func landing(_ card: Int) -> Double { fallStart(card) + fall }

    /// How hard a card's landing is felt, 0 to 1. The last one, which ends the fall, is the firmest.
    static func strength(_ card: Int) -> Double { card == cards - 1 ? 0.85 : 0.6 }

    /// How far a card has fallen: 0 above the screen, 1 in the wallet. It speeds up as a dropped thing does.
    static func fallen(_ card: Int, at time: Double) -> Double {
        let part = clamp((time - fallStart(card)) / fall)
        return part * part
    }

    /// How far a card leans as it falls, in degrees, straight by the time it is in the wallet.
    static func tilt(_ card: Int, at time: Double) -> Double {
        [-5, 4, -3][card % 3] * (1 - fallen(card, at: time))
    }

    /// How deep the leather is pressed in, in points: at once on a landing, then back past flat and still.
    static func press(at time: Double) -> Double {
        (0..<cards).reduce(0) { sum, card in
            let since = time - landing(card)
            guard since > 0, since < springBack else { return sum }
            let left = 1 - since / springBack
            return sum + dent * sin(since / springBack * 2.5 * .pi) * left * left
        }
    }

    /// The move from the middle of the screen to the wallet's place on the main screen, 0 to 1, eased at both ends.
    static func settled(at time: Double) -> Double { eased((time - settleStart) / (length - settleStart)) }

    private static func eased(_ value: Double) -> Double {
        let part = clamp(value)
        return part * part * (3 - 2 * part)
    }

    private static func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }

    /// One launch's splash. The cards fall only on the way to the first screen. A launch that lands on home has them in
    /// the wallet from its first frame, and the wallet only moves to its place (owner, 30 Dec 2026).
    struct Motion: Equatable, Sendable {
        let falls: Bool

        /// When each card's landing is felt.
        var landings: [Double] { falls ? (0..<cards).map(landing) : [] }
        /// On the way to home the wallet stands until iOS has faded its launch picture out, or two are seen.
        var settleStart: Double { falls ? SplashTimeline.settleStart : 0.2 }
        /// The move takes as long either way.
        var length: Double { settleStart + SplashTimeline.length - SplashTimeline.settleStart }
        /// When the rest of the page begins to come in. Home has the wallet's place 60 points up and its figures where the
        /// wallet comes from, so there it is once the wallet has gone.
        var arrival: Double { falls ? settleStart : length }

        func fallen(_ card: Int, at time: Double) -> Double { falls ? SplashTimeline.fallen(card, at: time) : 1 }
        func tilt(_ card: Int, at time: Double) -> Double { falls ? SplashTimeline.tilt(card, at: time) : 0 }
        func press(at time: Double) -> Double { falls ? SplashTimeline.press(at: time) : 0 }
        func settled(at time: Double) -> Double { eased((time - settleStart) / (length - settleStart)) }
    }
}
