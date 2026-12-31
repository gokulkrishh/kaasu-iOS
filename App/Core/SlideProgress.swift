import Foundation

/// The sums behind a slide to confirm, with no drawing in them. Progress is 0 with the knob at rest and 1 at the end.
nonisolated enum SlideProgress {
    /// Let go from here on and it counts.
    static let enough = 0.85
    /// The knob's spring when it goes by itself, to the end or back: how long, in seconds, and how much it bounces.
    static let knobSpring = (duration: 0.35, bounce: 0.15)
    /// The label has faded out by here.
    private static let labelGone = 1.0 / 3

    /// `moved` is how far the finger has gone towards the end, in points, and `room` is how far the knob can go.
    static func progress(moved: Double, room: Double) -> Double {
        guard room > 0 else { return 0 }
        return min(max(moved / room, 0), 1)
    }

    static func isEnough(_ progress: Double) -> Bool { progress >= enough }

    /// A tick is felt at each twelfth of the way, about every 24 points.
    static func tick(at progress: Double) -> Int { Int((progress * 12).rounded(.down)) }

    /// How hard a tick is: harder towards the end.
    static func tickStrength(at progress: Double) -> Double { 0.4 + 0.5 * min(max(progress, 0), 1) }

    static func labelOpacity(at progress: Double) -> Double { min(max(1 - progress / labelGone, 0), 1) }

    /// The knob leaves colour behind it on the track. This is how wide that is: from the track's leading end to the
    /// far side of the knob and the track's own edge round it, so the knob sits in its round end. `height` is the
    /// track's, which is also the knob and the edge on both sides of it, and `room` is how far the knob can go.
    static func trail(at progress: Double, room: Double, height: Double) -> Double {
        height + min(max(progress, 0), 1) * max(room, 0)
    }

    /// At rest there is no colour round the knob. It has come in by here.
    private static let trailThere = 0.08

    static func trailOpacity(at progress: Double) -> Double { min(max(progress / trailThere, 0), 1) }
}

/// How a slide to confirm closes once it has been slid to the end (owner, 30 Dec 2026: "On sliding to rigth, it should
/// shirk to middle with tick"): the track draws in from both ends to a circle in the middle, which holds a spinner
/// while the work goes on and a tick once it is done. The knob goes to the middle as the track closes, fading on the
/// way, so it is never left standing outside the track. Times are in seconds.
nonisolated enum SlideClose {
    /// From letting go until the track starts to close. The knob lands at the end first.
    static let waits = 0.2
    /// The spring that closes it, and opens it again if the work fails.
    static let takes = 0.4
    /// The knob has faded out this far into the closing, on its way to the middle or there already: as the spinner
    /// starts to come in.
    static let knobFades = 0.15
    /// The spinner comes in as the circle forms, this long after the track starts to close.
    static let markAfter = 0.15
    /// The spinner goes this fast, and the tick starts as it has gone.
    static let spinnerGoes = 0.1
    /// How long the tick takes to draw, from its short stroke to its long one.
    static let tickDraws = 0.3

    /// How far the knob goes as the track closes: from the track's end to its middle, where the circle forms round
    /// the knob. `room` is how far the knob can go, which is the track less the circle, so half of it is as far as
    /// each end of the track comes in. At that end's pace the knob stays as far inside it as it is at rest.
    static func carries(room: Double) -> Double { max(room, 0) / 2 }

    /// From letting go until the track is a circle.
    static var whole: Double { waits + takes }
    /// From the work being done until the tick is whole.
    static var ticked: Double { spinnerGoes + tickDraws }
}
