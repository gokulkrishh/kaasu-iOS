import Foundation

/// The splash as a function of time, with no drawing in it: three cards fall into the wallet one after another, the
/// leather gives a little as each lands, then the wallet moves to its place on the first screen.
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

    /// With more cards than three, which an owner who added some has, they come closer together, and the last one still
    /// lands when the third did.
    static func fallStart(_ card: Int, of count: Int = cards) -> Double {
        0.08 + 0.54 * Double(card) / Double(max(count - 1, 1))
    }
    static func landing(_ card: Int, of count: Int = cards) -> Double { fallStart(card, of: count) + fall }

    /// How hard a card's landing is felt, 0 to 1. The last one, which ends the fall, is the firmest.
    static func strength(_ card: Int, of count: Int = cards) -> Double { card == count - 1 ? 0.85 : 0.6 }

    /// How far a card has fallen: 0 above the screen, 1 in the wallet. It speeds up as a dropped thing does.
    static func fallen(_ card: Int, of count: Int = cards, at time: Double) -> Double {
        let part = clamp((time - fallStart(card, of: count)) / fall)
        return part * part
    }

    /// How far a card leans as it falls, in degrees, straight by the time it is in the wallet.
    static func tilt(_ card: Int, of count: Int = cards, at time: Double) -> Double {
        [-5, 4, -3][card % 3] * (1 - fallen(card, of: count, at: time))
    }

    /// How deep the leather is pressed in, in points: at once on a landing, then back past flat and still.
    static func press(of count: Int = cards, at time: Double) -> Double {
        (0..<count).reduce(0) { sum, card in
            let since = time - landing(card, of: count)
            guard since > 0, since < springBack else { return sum }
            let left = 1 - since / springBack
            return sum + dent * sin(since / springBack * 2.5 * .pi) * left * left
        }
    }

    /// The move from the middle of the screen to the wallet's place on the main screen, 0 to 1, eased at both ends.
    static func settled(at time: Double) -> Double {
        let part = clamp((time - settleStart) / (length - settleStart))
        return part * part * (3 - 2 * part)
    }

    private static func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }
}
