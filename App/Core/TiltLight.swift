import Foundation

/// Where the wallet's light sits for the way the iPhone is held, with no sensor in it, so it can be tested anywhere.
///
/// It takes the pull of gravity along the screen as the motion sensor gives it, sideways (`x`) and up the screen (`y`),
/// each from -1 to 1, and answers in the wallet's own measure of a turn: 1 is as much as turning the wallet 40 degrees
/// by hand. The way the phone is held when the app comes to the front counts as no turn, and that resting pose slowly
/// follows the hand, so the light always drifts back to where the leather was drawn with it. Small shakes are smoothed
/// away, and a change too small to see isn't reported, so nothing is drawn again while the phone is still.
nonisolated struct TiltLight: Sendable {
    nonisolated struct Turn: Equatable, Sendable {
        var x = 0.0
        var y = 0.0
    }

    /// The furthest the light goes, however far the phone is tipped.
    static let reach = 0.8
    /// A change smaller than this can't be seen.
    static let step = 0.004

    /// How far the light is turned now.
    private(set) var turn = Turn()

    private var rest: Turn?
    private var shown = Turn()

    /// Tipping the phone about 20 degrees turns the light as far as it goes.
    private static let gain = 2.3
    /// Seconds for the resting pose to follow the hand most of the way.
    private static let settling = 4.0
    /// Seconds for the light to catch up with the phone.
    private static let easing = 0.08

    /// Takes one reading, `seconds` after the one before. True when the light has moved enough to draw again.
    mutating func take(x: Double, y: Double, after seconds: Double) -> Bool {
        guard var rest else {
            rest = Turn(x: x, y: y)
            return false
        }
        let follow = Self.part(seconds, of: Self.settling)
        rest.x += (x - rest.x) * follow
        rest.y += (y - rest.y) * follow
        self.rest = rest

        let ease = Self.part(seconds, of: Self.easing)
        turn.x += (Self.reached((x - rest.x) * Self.gain) - turn.x) * ease
        turn.y += (Self.reached((y - rest.y) * Self.gain) - turn.y) * ease

        // Back where the leather was drawn: say so once, exactly, so the light can be switched off.
        if abs(turn.x) < Self.step / 2, abs(turn.y) < Self.step / 2 {
            turn = Turn()
            guard shown != turn else { return false }
            shown = turn
            return true
        }
        guard abs(turn.x - shown.x) >= Self.step || abs(turn.y - shown.y) >= Self.step else { return false }
        shown = turn
        return true
    }

    /// How much of the way a value gets in `seconds`, when it takes `time` to get most of the way.
    private static func part(_ seconds: Double, of time: Double) -> Double {
        1 - exp(-max(seconds, 0) / time)
    }

    private static func reached(_ value: Double) -> Double { min(max(value, -reach), reach) }
}
