import Foundation

/// The splash as a function of time, with no drawing in it: three cards fall into the wallet one after another, light
/// crosses each one, the leather gives a little as it lands, then the wallet moves to its place on the main screen.
/// Seconds and design points (the wallet is 358 points wide).
nonisolated enum SplashTimeline {
    static let cards = 3
    static let settleStart = 1.0
    static let length = 1.4

    private static let fall = 0.32
    private static let shine = 0.55
    private static let dent = 7.0
    private static let springBack = 0.35

    static func fallStart(_ card: Int) -> Double { 0.10 + 0.20 * Double(card) }
    static func landing(_ card: Int) -> Double { fallStart(card) + fall }

    /// How far a card has fallen: 0 above the screen, 1 in the wallet. It speeds up as a dropped thing does.
    static func fallen(_ card: Int, at time: Double) -> Double {
        let part = clamp((time - fallStart(card)) / fall)
        return part * part
    }

    /// How far a card leans as it falls, in degrees, straight by the time it is in the wallet.
    static func tilt(_ card: Int, at time: Double) -> Double {
        [-5, 4, -3][card % 3] * (1 - fallen(card, at: time))
    }

    /// How far the light has crossed a card, 0 to 1. At 0 and at 1 it is off the card.
    static func light(_ card: Int, at time: Double) -> Double { clamp((time - fallStart(card)) / shine) }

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
    static func settled(at time: Double) -> Double {
        let part = clamp((time - settleStart) / (length - settleStart))
        return part * part * (3 - 2 * part)
    }

    private static func clamp(_ value: Double) -> Double { min(max(value, 0), 1) }
}
