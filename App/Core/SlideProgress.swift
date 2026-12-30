import Foundation

/// The sums behind a slide to confirm, with no drawing in them. Progress is 0 with the knob at rest and 1 at the end.
nonisolated enum SlideProgress {
    /// Let go from here on and it counts.
    static let enough = 0.85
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
}
